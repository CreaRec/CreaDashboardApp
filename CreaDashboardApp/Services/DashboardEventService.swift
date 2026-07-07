import Foundation

final class DashboardEventService {
    private let baseURL: URL
    private var task: Task<Void, Never>?

    init(baseURL: URL = APIConfiguration.baseURL) {
        self.baseURL = baseURL
    }

    func start(onUpdate: @escaping @Sendable () -> Void) {
        stop()

        task = Task {
            while !Task.isCancelled {
                do {
                    try await consumeEvents(onUpdate: onUpdate)
                } catch {
                    if Task.isCancelled { return }
                    try? await Task.sleep(for: .seconds(5))
                }
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }

    private func consumeEvents(onUpdate: @escaping @Sendable () -> Void) async throws {
        guard let url = URL(string: "/api/events", relativeTo: baseURL) else { return }

        var request = URLRequest(url: url)
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        request.timeoutInterval = .infinity

        let (bytes, response) = try await URLSession.shared.bytes(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200 ... 299).contains(httpResponse.statusCode) else {
            throw APIError.httpStatus((response as? HTTPURLResponse)?.statusCode ?? -1)
        }

        var currentEvent: String?
        var dataLines: [String] = []

        for try await line in bytes.lines {
            if Task.isCancelled { break }

            if line.isEmpty {
                if currentEvent == "dashboard.updated" {
                    await MainActor.run {
                        onUpdate()
                    }
                }
                currentEvent = nil
                dataLines.removeAll()
                continue
            }

            if line.hasPrefix("event:") {
                currentEvent = line.dropFirst(6).trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("data:") {
                dataLines.append(String(line.dropFirst(5).trimmingCharacters(in: .whitespaces)))
            }
        }
    }

    deinit {
        stop()
    }
}
