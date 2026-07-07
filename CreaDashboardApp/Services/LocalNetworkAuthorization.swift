import Foundation
import Network

/// Triggers the iOS Local Network permission dialog before HTTP requests to LAN IPs.
enum LocalNetworkAuthorization {
    private static let bonjourType = "_http._tcp"

    static func requestIfNeeded() async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let browser = NWBrowser(for: .bonjour(type: bonjourType, domain: nil), using: .tcp)
            let lock = NSLock()
            var resumed = false

            func finish() {
                lock.lock()
                defer { lock.unlock() }
                guard !resumed else { return }
                resumed = true
                browser.cancel()
                continuation.resume()
            }

            browser.stateUpdateHandler = { state in
                switch state {
                case .ready, .failed:
                    finish()
                default:
                    break
                }
            }

            browser.browseResultsChangedHandler = { _, _ in
                finish()
            }

            browser.start(queue: .main)

            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                finish()
            }
        }
    }
}
