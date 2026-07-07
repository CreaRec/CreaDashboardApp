import SwiftUI
import Charts

struct DashboardCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color(.separator).opacity(0.35), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }
}

struct CardHeader: View {
    let icon: String
    let iconColor: Color
    let title: String
    var integrationLabel: String?
    var integration: IntegrationStatus?

    var body: some View {
        HStack {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(iconColor)
                    .frame(width: 32, height: 32)
                    .background(iconColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
            }

            Spacer()

            if let integration, let integrationLabel {
                IntegrationBadge(label: integrationLabel, status: integration)
            }
        }
        .padding(.bottom, 12)
    }
}

struct IntegrationBadge: View {
    let label: String
    let status: IntegrationStatus

    private var displayLabel: String {
        status.connected ? label : "Не подключено"
    }

    private var dotColor: Color {
        guard status.connected else { return .gray.opacity(0.5) }

        switch status.syncStatus {
        case .error:
            return .red
        case .success:
            return .green
        case .skipped:
            return .orange
        case .none:
            return .gray.opacity(0.5)
        }
    }

    private var statusTitle: String {
        guard status.connected else { return "Интеграция не настроена" }

        switch status.syncStatus {
        case .error:
            return status.syncError ?? "Ошибка синхронизации"
        case .success:
            return "Синхронизация работает"
        case .skipped:
            return "Последняя синхронизация пропущена"
        case .none:
            return "Ожидание первой синхронизации"
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(dotColor)
                .frame(width: 6, height: 6)
            Text(displayLabel)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(.secondarySystemBackground))
        .clipShape(Capsule())
        .help(statusTitle)
    }
}

struct ConsumptionLineChart: View {
    let readings: [UtilityReading]
    let unit: String
    let color: Color

    private var chartData: [ChartPoint] {
        readings
            .sorted { $0.month < $1.month }
            .map { ChartPoint(label: DashboardFormatters.formatMonthLabel($0.month), value: $0.consumption) }
    }

    var body: some View {
        Chart(chartData) { point in
            LineMark(
                x: .value("Месяц", point.label),
                y: .value("Потребление", point.value)
            )
            .foregroundStyle(color)
            .lineStyle(StrokeStyle(lineWidth: 2))
            .symbol(Circle().strokeBorder(lineWidth: 2))

            PointMark(
                x: .value("Месяц", point.label),
                y: .value("Потребление", point.value)
            )
            .foregroundStyle(color)
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisValueLabel()
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic) { _ in
                AxisValueLabel()
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(height: 120)
    }
}

struct BillsLineChart: View {
    let readings: [BillPoint]
    let color: Color

    private var chartData: [ChartPoint] {
        readings
            .sorted { $0.month < $1.month }
            .map { ChartPoint(label: DashboardFormatters.formatMonthLabel($0.month), value: $0.amount) }
    }

    var body: some View {
        Chart(chartData) { point in
            LineMark(
                x: .value("Месяц", point.label),
                y: .value("Сумма", point.value)
            )
            .foregroundStyle(color)
            .lineStyle(StrokeStyle(lineWidth: 2))
            .symbol(Circle().strokeBorder(lineWidth: 2))

            PointMark(
                x: .value("Месяц", point.label),
                y: .value("Сумма", point.value)
            )
            .foregroundStyle(color)
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisValueLabel()
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic) { _ in
                AxisValueLabel()
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(height: 120)
    }
}

private struct ChartPoint: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
}

struct SortableWidgetContainer<Content: View>: View {
    let widgetID: WidgetID
    let onMove: (Int, Int) -> Void
    let visibleOrder: [WidgetID]
    @ViewBuilder let content: () -> Content

    @State private var isTargeted = false

    var body: some View {
        content()
            .overlay(alignment: .topTrailing) {
                Image(systemName: "line.3.horizontal")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(8)
                    .background(Color(.systemBackground).opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .padding(8)
                    .opacity(0.85)
            }
            .overlay {
                if isTargeted {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.blue, lineWidth: 2)
                }
            }
            .draggable(widgetID.rawValue) {
                content()
                    .frame(width: 280)
                    .opacity(0.85)
            }
            .dropDestination(for: String.self) { items, _ in
                guard let draggedID = items.first,
                      let fromWidget = WidgetID(rawValue: draggedID),
                      let fromIndex = visibleOrder.firstIndex(of: fromWidget),
                      let toIndex = visibleOrder.firstIndex(of: widgetID) else {
                    return false
                }

                onMove(fromIndex, toIndex)
                return true
            } isTargeted: { targeted in
                isTargeted = targeted
            }
    }
}
