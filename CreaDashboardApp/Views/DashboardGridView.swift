import SwiftUI

struct WidgetViewFactory {
    @ViewBuilder
    static func view(for widget: WidgetID, data: DashboardData) -> some View {
        switch widget {
        case .electricityMonthly:
            UtilityMonthlyCard(
                data: data.electricityMonthly,
                color: Color(red: 0.96, green: 0.62, blue: 0.04),
                integrationLabel: "Smart Meter Texas"
            )
        case .electricityBills:
            UtilityBillsCard(
                title: data.electricityBills.label,
                currentAmount: data.electricityBills.currentAmount,
                readings: data.electricityBills.readings,
                color: Color(red: 0.96, green: 0.62, blue: 0.04),
                integrationLabel: "Champion",
                integration: data.electricityBills.integration
            )
        case .electricityIntervals:
            ElectricityIntervalsCardView(data: data.electricityIntervals)
        case .electricityCurrent:
            ElectricityCurrentCardView(data: data.electricityCurrent)
        case .waterMonthly:
            WaterMonthlyCardView(data: data.waterMonthly)
        case .waterBills:
            UtilityBillsCard(
                title: data.waterBills.label,
                currentAmount: data.waterBills.currentAmount,
                readings: data.waterBills.readings,
                color: Color(red: 0.23, green: 0.51, blue: 0.96),
                integrationLabel: "WaterSmart",
                integration: data.waterBills.integration
            )
        case .waterDaily:
            WaterDailyCardView(data: data.waterDaily)
        case .gasMonthly:
            GasMonthlyCardView(data: data.gasMonthly)
        case .gasBills:
            UtilityBillsCard(
                title: data.gasBills.label,
                currentAmount: data.gasBills.currentAmount,
                readings: data.gasBills.readings,
                color: Color(red: 0.94, green: 0.27, blue: 0.27),
                integrationLabel: "Atmos",
                integration: data.gasBills.integration
            )
        case .localRestrictions:
            LocalRestrictionsCardView(data: data.restrictions)
        case .calendar:
            CalendarWidgetView(events: data.calendar)
        case .reminders:
            RemindersListView(reminders: data.reminders)
        case .notes:
            NotesPanelView(notes: data.notes)
        }
    }
}

struct DashboardGridView: View {
    @ObservedObject var viewModel: DashboardViewModel

    private func columnCount(for width: CGFloat) -> Int {
        if width >= 1024 { return 3 }
        if width >= 640 { return 2 }
        return 1
    }

    private func gridColumns(for width: CGFloat) -> [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: 24),
            count: columnCount(for: width)
        )
    }

    var body: some View {
        GeometryReader { geometry in
            let availableWidth = geometry.size.width
            let columns = gridColumns(for: availableWidth)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if viewModel.isLoadingDashboard {
                        Text("Загрузка дашборда...")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 80)
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundStyle(.red)
                            .padding(.horizontal, 24)
                    }

                    if !viewModel.isLoadingDashboard && viewModel.visibleWidgetOrder.isEmpty {
                        ContentUnavailableView(
                            "Все виджеты скрыты",
                            systemImage: "square.grid.3x3.square",
                            description: Text("Включите виджеты в меню «Виджеты».")
                        )
                        .padding(.top, 80)
                    } else if let data = viewModel.data, !viewModel.isLoadingDashboard {
                        LazyVGrid(columns: columns, spacing: 24) {
                            ForEach(viewModel.visibleWidgetOrder) { widget in
                                SortableWidgetContainer(
                                    widgetID: widget,
                                    onMove: viewModel.moveWidget(fromVisibleIndex:toVisibleIndex:),
                                    visibleOrder: viewModel.visibleWidgetOrder
                                ) {
                                    WidgetViewFactory.view(for: widget, data: data)
                                }
                            }
                        }
                        .frame(maxWidth: 1280)
                        .frame(maxWidth: .infinity)
                        .padding(24)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .refreshable {
                await viewModel.refresh()
            }
        }
    }
}
