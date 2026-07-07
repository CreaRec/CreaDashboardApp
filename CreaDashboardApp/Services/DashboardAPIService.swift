import Foundation
import os

struct DashboardAPIService {
    private static let log = Logger(subsystem: "com.crearec.CreaDashboardApp", category: "API")
    private let client: DashboardAPIClient

    init(client: DashboardAPIClient = DashboardAPIClient()) {
        self.client = client
    }

    func fetchAllDashboardData() async throws -> DashboardData {
        Self.log.info("Fetching dashboard data from \(APIConfiguration.baseURL.absoluteString, privacy: .public)")

        async let utilities = fetchUtilities()
        async let electricityMonthly = fetchElectricityMonthly()
        async let electricityBills = fetchElectricityBills()
        async let electricityIntervals = fetchElectricityIntervals()
        async let electricityCurrent = fetchElectricityCurrent()
        async let waterMonthly = fetchWaterMonthly()
        async let waterBills = fetchWaterBills()
        async let waterDaily = fetchWaterDaily()
        async let gasMonthly = fetchGasMonthly()
        async let gasBills = fetchGasBills()
        async let calendar = fetchCalendar()
        async let reminders = fetchReminders()
        async let notes = fetchNotes()
        async let restrictions = fetchRestrictions()

        do {
            _ = try await utilities

            return DashboardData(
                electricityMonthly: try await electricityMonthly,
                electricityBills: try await electricityBills,
                electricityIntervals: try await electricityIntervals,
                electricityCurrent: try await electricityCurrent,
                waterMonthly: try await waterMonthly,
                waterBills: try await waterBills,
                waterDaily: try await waterDaily,
                gasMonthly: try await gasMonthly,
                gasBills: try await gasBills,
                restrictions: try await restrictions,
                calendar: try await calendar,
                reminders: try await reminders,
                notes: try await notes
            )
        } catch {
            Self.log.error("Dashboard fetch failed: \(error.localizedDescription, privacy: .public)")
            throw error
        }
    }

    func fetchLayout() async throws -> WidgetLayout {
        try await client.fetch("/api/layout")
    }

    func saveLayout(order: [WidgetID], visibility: [WidgetID: Bool]) async throws -> WidgetLayout {
        let payload = WidgetLayoutSavePayload(
            order: order,
            visibility: WidgetLayout.buildFullVisibility(visibility)
        )
        return try await client.fetch("/api/layout", method: .put, body: payload)
    }

    private func fetchUtilities() async throws -> UtilitiesMap {
        let raw: [String: UtilityData] = try await client.fetch("/api/utilities")
        var map: UtilitiesMap = [:]
        for (key, value) in raw {
            if let type = UtilityType(rawValue: key) {
                map[type] = value
            }
        }
        return map
    }

    private func fetchElectricityMonthly() async throws -> ElectricityMonthlyData {
        try await client.fetch("/api/electricity/monthly")
    }

    private func fetchElectricityBills() async throws -> ElectricityBillsData {
        try await client.fetch("/api/electricity/bills")
    }

    private func fetchElectricityIntervals(date: String? = nil) async throws -> ElectricityIntervalsData {
        var path = "/api/electricity/intervals"
        if let date {
            path += "?date=\(date.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? date)"
        }
        return try await client.fetch(path)
    }

    private func fetchElectricityCurrent() async throws -> ElectricityCurrentData {
        try await client.fetch("/api/electricity/current")
    }

    private func fetchWaterMonthly() async throws -> WaterMonthlyData {
        try await client.fetch("/api/water/monthly")
    }

    private func fetchWaterBills() async throws -> WaterBillsData {
        try await client.fetch("/api/water/bills")
    }

    private func fetchWaterDaily(date: String? = nil) async throws -> WaterDailyData {
        var path = "/api/water/daily"
        if let date {
            path += "?date=\(date.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? date)"
        }
        return try await client.fetch(path)
    }

    private func fetchGasMonthly() async throws -> GasMonthlyData {
        try await client.fetch("/api/gas/monthly")
    }

    private func fetchGasBills() async throws -> GasBillsData {
        try await client.fetch("/api/gas/bills")
    }

    private func fetchRestrictions() async throws -> RestrictionsData {
        try await client.fetch("/api/restrictions")
    }

    private func fetchCalendar() async throws -> [CalendarEvent] {
        try await client.fetch("/api/calendar")
    }

    private func fetchReminders() async throws -> [Reminder] {
        try await client.fetch("/api/reminders")
    }

    private func fetchNotes() async throws -> [Note] {
        try await client.fetch("/api/notes")
    }
}

private struct WidgetLayoutSavePayload: Encodable {
    let order: [WidgetID]
    let visibility: [String: Bool]

    init(order: [WidgetID], visibility: [WidgetID: Bool]) {
        self.order = order
        self.visibility = Dictionary(uniqueKeysWithValues: visibility.map { ($0.key.rawValue, $0.value) })
    }
}
