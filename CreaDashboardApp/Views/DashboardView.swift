import SwiftUI

struct DashboardView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel: DashboardViewModel
    @State private var showWidgetPanel = false

    init(viewModel: DashboardViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            DashboardHeaderView(viewModel: viewModel, showWidgetPanel: $showWidgetPanel)
            DashboardGridView(viewModel: viewModel)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task {
                    await viewModel.reloadAfterReturningToApp()
                }
            }
        }
    }
}

#Preview(traits: .landscapeLeft) {
    DashboardView(viewModel: DashboardViewModel(previewData: MockDashboardData.sample))
}

#Preview("Portrait", traits: .portrait) {
    DashboardView(viewModel: DashboardViewModel(previewData: MockDashboardData.sample))
}
