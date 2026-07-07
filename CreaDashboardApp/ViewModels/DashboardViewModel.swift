import Foundation
import SwiftUI

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published private(set) var data: DashboardData?
    @Published var layout = WidgetLayout(order: [], visibility: [:])
    @Published private(set) var isLoading = true
    @Published private(set) var isLayoutLoading = true
    @Published private(set) var isRefreshing = false
    @Published private(set) var dataError: String?
    @Published private(set) var layoutError: String?
    @Published private(set) var lastUpdatedAt: Date?
    @Published var now = Date()

    private let apiService: DashboardAPIService
    private let eventService: DashboardEventService
    private var clockTimer: Timer?
    private var refreshTimer: Timer?
    private var lifecycleTask: Task<Void, Never>?
    private var saveLayoutTask: Task<Void, Error>?
    private var hasStartedRealtimeUpdates = false

    var isLoadingDashboard: Bool {
        isLoading || isLayoutLoading
    }

    var errorMessage: String? {
        dataError ?? layoutError
    }

    var visibleWidgetOrder: [WidgetID] {
        layout.order.filter { layout.visibility[$0] ?? true }
    }

    init(
        apiService: DashboardAPIService = DashboardAPIService(),
        eventService: DashboardEventService = DashboardEventService(),
        previewData: DashboardData? = nil
    ) {
        self.apiService = apiService
        self.eventService = eventService

        if let previewData {
            data = previewData
            layout = MockDashboardData.defaultLayout
            isLoading = false
            isLayoutLoading = false
            lastUpdatedAt = Date()
        }

        startClock()

        if previewData == nil {
            startLifecycle()
        }
    }

    deinit {
        clockTimer?.invalidate()
        refreshTimer?.invalidate()
        lifecycleTask?.cancel()
        eventService.stop()
    }

    func refresh() async {
        await loadData(isBackground: true)
    }

    func reloadAfterReturningToApp() async {
        await loadData(isBackground: data != nil)
        if data != nil && !hasStartedRealtimeUpdates {
            startRealtimeUpdates()
        }
    }

    func setVisibility(for widget: WidgetID, visible: Bool) {
        guard layout.isLoaded else { return }

        let previousVisibility = layout.visibility
        var nextVisibility = layout.visibility
        nextVisibility[widget] = visible
        layout.visibility = WidgetLayout.buildFullVisibility(nextVisibility)

        Task {
            do {
                try await persistLayout()
                layoutError = nil
            } catch {
                layout.visibility = previousVisibility
                layoutError = "Не удалось сохранить видимость виджетов"
            }
        }
    }

    func moveWidget(fromVisibleIndex source: Int, toVisibleIndex destination: Int) {
        guard source != destination, layout.isLoaded else { return }

        var visible = visibleWidgetOrder
        guard source >= 0, source < visible.count,
              destination >= 0, destination < visible.count else { return }

        let moved = visible.remove(at: source)
        visible.insert(moved, at: destination)

        let previousOrder = layout.order
        var nextOrder: [WidgetID] = []
        var visibleIndex = 0

        for widget in layout.order {
            if layout.visibility[widget] ?? true {
                nextOrder.append(visible[visibleIndex])
                visibleIndex += 1
            } else {
                nextOrder.append(widget)
            }
        }

        layout.order = nextOrder

        Task {
            do {
                try await persistLayout()
                layoutError = nil
            } catch {
                layout.order = previousOrder
                layoutError = "Не удалось сохранить расположение виджетов"
            }
        }
    }

    private func startLifecycle() {
        lifecycleTask = Task {
            await LocalNetworkAuthorization.requestIfNeeded()
            try? await Task.sleep(for: .milliseconds(500))

            await loadInitialDataWithRetry()
            startRealtimeUpdates()
        }
    }

    private func loadInitialDataWithRetry() async {
        let maxAttempts = 4

        for attempt in 1 ... maxAttempts {
            async let dataLoad: Void = loadData(isBackground: false)
            async let layoutLoad: Void = loadLayout()
            _ = await (dataLoad, layoutLoad)

            if data != nil {
                return
            }

            guard attempt < maxAttempts, shouldRetry(error: dataError) else {
                return
            }

            try? await Task.sleep(for: .seconds(2))
        }
    }

    private func startRealtimeUpdates() {
        guard !hasStartedRealtimeUpdates else { return }
        hasStartedRealtimeUpdates = true
        startRefreshTimer()
        eventService.start { [weak self] in
            Task { @MainActor in
                await self?.loadData(isBackground: true)
            }
        }
    }

    private func loadLayout() async {
        isLayoutLoading = true
        defer { isLayoutLoading = false }

        do {
            layout = try await apiService.fetchLayout()
            layoutError = nil
        } catch {
            layoutError = Self.localizedError(error, fallback: "Не удалось загрузить расположение виджетов")
        }
    }

    private func loadData(isBackground: Bool) async {
        if isBackground {
            isRefreshing = true
        }

        defer {
            if isBackground {
                isRefreshing = false
            } else {
                isLoading = false
            }
        }

        do {
            data = try await apiService.fetchAllDashboardData()
            lastUpdatedAt = Date()
            dataError = nil
        } catch {
            if !isBackground || data == nil {
                dataError = Self.localizedError(error, fallback: "Не удалось загрузить данные дашборда")
            }
        }
    }

    private func shouldRetry(error: String?) -> Bool {
        guard let error else { return true }
        return error.contains("локальной сети") || error.contains("интернет") || error.contains("API: 5")
    }

    private static func localizedError(_ error: Error, fallback: String) -> String {
        if isLocalNetworkError(error) {
            return "Нет доступа к локальной сети. Разрешите доступ: Настройки → Конфиденциальность → Локальная сеть → CreaDashboard, затем потяните экран вниз для обновления."
        }

        if let apiError = error as? APIError {
            return apiError.localizedDescription
        }

        let description = error.localizedDescription
        if !description.isEmpty {
            return "\(fallback): \(description)"
        }

        return fallback
    }

    private static func isLocalNetworkError(_ error: Error) -> Bool {
        var current: NSError? = error as NSError
        while let nsError = current {
            if nsError.domain == NSURLErrorDomain,
               nsError.code == NSURLErrorNotConnectedToInternet || nsError.code == NSURLErrorCannotConnectToHost {
                return true
            }
            if let description = nsError.userInfo["_NSURLErrorNWPathKey"] as? String,
               description.contains("Local network prohibited") {
                return true
            }
            current = nsError.userInfo[NSUnderlyingErrorKey] as? NSError
        }
        return false
    }

    private func persistLayout() async throws {
        let order = layout.order
        let visibility = layout.visibility
        let previousSave = saveLayoutTask

        let task = Task<Void, Error> {
            if let previousSave {
                _ = try? await previousSave.value
            }
            let saved = try await apiService.saveLayout(order: order, visibility: visibility)
            await MainActor.run {
                self.layout = saved
            }
        }

        saveLayoutTask = task
        try await task.value
    }

    private func startClock() {
        clockTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.now = Date()
            }
        }
    }

    private func startRefreshTimer() {
        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(
            withTimeInterval: APIConfiguration.refreshInterval,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                await self?.loadData(isBackground: true)
            }
        }
    }
}
