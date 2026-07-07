import SwiftUI

@main
struct CreaDashboardApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView(viewModel: DashboardViewModel())
        }
    }
}
