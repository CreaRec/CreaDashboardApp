import SwiftUI
import Charts

private let electricityColor = Color(red: 0.96, green: 0.62, blue: 0.04)
private let waterColor = Color(red: 0.23, green: 0.51, blue: 0.96)
private let gasColor = Color(red: 0.94, green: 0.27, blue: 0.27)

struct UtilityMonthlyCard: View {
    let data: ElectricityMonthlyData
    let color: Color
    let integrationLabel: String

    var body: some View {
        DashboardCard {
            CardHeader(
                icon: "bolt.fill",
                iconColor: color,
                title: data.label,
                integrationLabel: integrationLabel,
                integration: data.integration
            )

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(DashboardFormatters.number(data.currentConsumption, maximumFractionDigits: 0))
                    .font(.title.weight(.semibold))
                Text(data.unit)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if data.estimatedCost {
                Text("Оценка: \(DashboardFormatters.usd(data.currentCost))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else if data.currentCost > 0 {
                Text("Счёт: \(DashboardFormatters.usd(data.currentCost))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            }

            ConsumptionLineChart(readings: data.readings, unit: data.unit, color: color)
        }
    }
}

struct WaterMonthlyCardView: View {
    let data: WaterMonthlyData

    var body: some View {
        DashboardCard {
            CardHeader(
                icon: "drop.fill",
                iconColor: waterColor,
                title: data.label,
                integrationLabel: "WaterSmart",
                integration: data.integration
            )

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(DashboardFormatters.number(data.currentConsumption, maximumFractionDigits: 0))
                    .font(.title.weight(.semibold))
                Text(data.unit)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if data.estimatedCost {
                Text("Оценка: \(DashboardFormatters.usd(data.currentCost))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else if data.currentCost > 0 {
                Text("Счёт: \(DashboardFormatters.usd(data.currentCost))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            }

            ConsumptionLineChart(readings: data.readings, unit: data.unit, color: waterColor)
        }
    }
}

struct GasMonthlyCardView: View {
    let data: GasMonthlyData

    var body: some View {
        DashboardCard {
            CardHeader(
                icon: "flame.fill",
                iconColor: gasColor,
                title: data.label,
                integrationLabel: "Atmos",
                integration: data.integration
            )

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(DashboardFormatters.number(data.currentConsumption, maximumFractionDigits: 0))
                    .font(.title.weight(.semibold))
                Text(data.unit)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if data.estimatedCost {
                Text("Оценка: \(DashboardFormatters.usd(data.currentCost))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else if data.currentCost > 0 {
                Text("Счёт: \(DashboardFormatters.usd(data.currentCost))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            }

            ConsumptionLineChart(readings: data.readings, unit: data.unit, color: gasColor)
        }
    }
}

struct UtilityBillsCard: View {
    let title: String
    let currentAmount: Double
    let readings: [BillPoint]
    let color: Color
    let integrationLabel: String
    let integration: IntegrationStatus

    var body: some View {
        DashboardCard {
            CardHeader(
                icon: "doc.text.fill",
                iconColor: color,
                title: title,
                integrationLabel: integrationLabel,
                integration: integration
            )

            Text(DashboardFormatters.usd(currentAmount))
                .font(.title.weight(.semibold))
                .padding(.bottom, 8)

            BillsLineChart(readings: readings, color: color)
        }
    }
}

struct ElectricityCurrentCardView: View {
    let data: ElectricityCurrentData

    var body: some View {
        DashboardCard {
            CardHeader(
                icon: "gauge.with.dots.needle.67percent",
                iconColor: electricityColor,
                title: "Электричество (сейчас)",
                integrationLabel: "Smart Meter Texas",
                integration: data.integration
            )

            if let reading = data.readingKwh {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(DashboardFormatters.number(reading, maximumFractionDigits: 1))
                        .font(.largeTitle.weight(.semibold))
                    Text(data.unit)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                if let readAt = data.readAt {
                    Text("Обновлено \(DashboardFormatters.timeWithSeconds.string(from: readAt))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 4)
                }

                if let esiid = data.esiid {
                    Text("ESIID: \(esiid)")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .padding(.top, 2)
                }
            } else {
                Text("Нет данных")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct ElectricityIntervalsCardView: View {
    let data: ElectricityIntervalsData

    var body: some View {
        DashboardCard {
            CardHeader(
                icon: "chart.xyaxis.line",
                iconColor: electricityColor,
                title: "Электричество (15 мин)",
                integrationLabel: "Smart Meter Texas",
                integration: data.integration
            )

            Text(data.date)
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.bottom, 8)

            IntervalsLineChart(
                readings: data.readings,
                color: electricityColor,
                valueKey: \.kwh,
                label: { DashboardFormatters.time.string(from: $0.timestamp) }
            )
        }
    }
}

struct WaterDailyCardView: View {
    let data: WaterDailyData

    var body: some View {
        DashboardCard {
            CardHeader(
                icon: "calendar",
                iconColor: waterColor,
                title: "Вода (день)",
                integrationLabel: "WaterSmart",
                integration: data.integration
            )

            Text(data.month)
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.bottom, 8)

            DailyLineChart(readings: data.readings, color: waterColor)
        }
    }
}

private struct IntervalsLineChart: View {
    let readings: [ElectricityIntervalPoint]
    let color: Color
    let valueKey: KeyPath<ElectricityIntervalPoint, Double>
    let label: (ElectricityIntervalPoint) -> String

    var body: some View {
        Chart(readings) { point in
            LineMark(
                x: .value("Время", label(point)),
                y: .value("kWh", point[keyPath: valueKey])
            )
            .foregroundStyle(color)
            .lineStyle(StrokeStyle(lineWidth: 2))
        }
        .chartXAxis(.hidden)
        .frame(height: 120)
    }
}

private struct DailyLineChart: View {
    let readings: [WaterDailyPoint]
    let color: Color

    var body: some View {
        Chart(readings) { point in
            LineMark(
                x: .value("День", point.date),
                y: .value("Галлоны", point.gallons)
            )
            .foregroundStyle(color)
            .lineStyle(StrokeStyle(lineWidth: 2))
            .symbol(Circle().strokeBorder(lineWidth: 2))
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisValueLabel()
                    .font(.system(size: 8))
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(height: 120)
    }
}
