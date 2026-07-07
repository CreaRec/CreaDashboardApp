import Foundation

enum WidgetID: String, CaseIterable, Identifiable, Codable, Hashable {
    case electricityMonthly
    case electricityBills
    case electricityIntervals
    case electricityCurrent
    case waterMonthly
    case waterBills
    case waterDaily
    case gasMonthly
    case gasBills
    case localRestrictions
    case calendar
    case reminders
    case notes

    var id: String { rawValue }

    var label: String {
        switch self {
        case .electricityMonthly: "Электричество (месяц)"
        case .electricityBills: "Электричество (счет)"
        case .electricityIntervals: "Электричество (15 мин)"
        case .electricityCurrent: "Электричество (сейчас)"
        case .waterMonthly: "Вода (месяц)"
        case .waterBills: "Вода (счет)"
        case .waterDaily: "Вода (день)"
        case .gasMonthly: "Газ (месяц)"
        case .gasBills: "Газ (счет)"
        case .localRestrictions: "Местные ограничения"
        case .calendar: "Календарь"
        case .reminders: "Напоминания"
        case .notes: "Заметки"
        }
    }
}

enum SyncStatus: String, Codable {
    case success
    case error
    case skipped
}

struct UtilityReading: Identifiable, Hashable, Decodable {
    let month: String
    let consumption: Double
    let cost: Double

    var id: String { month }
}

struct IntegrationStatus {
    let connected: Bool
    let syncStatus: SyncStatus?
    let syncError: String?
}

struct ElectricityMonthlyData {
    let label: String
    let unit: String
    let currency: String
    let currentConsumption: Double
    let currentCost: Double
    let estimatedCost: Bool
    let readings: [UtilityReading]
    let integration: IntegrationStatus
}

struct BillPoint: Identifiable, Hashable, Decodable {
    let month: String
    let amount: Double

    var id: String { month }
}

struct ElectricityBillsData {
    let label: String
    let currency: String
    let currentAmount: Double
    let readings: [BillPoint]
    let integration: IntegrationStatus
}

struct ElectricityIntervalPoint: Identifiable, Hashable {
    let timestamp: Date
    let kwh: Double

    var id: Date { timestamp }
}

struct ElectricityIntervalsData {
    let date: String
    let unit: String
    let readings: [ElectricityIntervalPoint]
    let integration: IntegrationStatus
}

struct ElectricityCurrentData {
    let unit: String
    let readingKwh: Double?
    let readAt: Date?
    let esiid: String?
    let integration: IntegrationStatus
}

struct WaterDailyPoint: Identifiable, Hashable, Decodable {
    let date: String
    let gallons: Double

    var id: String { date }
}

struct WaterDailyData {
    let month: String
    let unit: String
    let readings: [WaterDailyPoint]
    let integration: IntegrationStatus
}

struct WaterBillsData {
    let label: String
    let currency: String
    let currentAmount: Double
    let readings: [BillPoint]
    let integration: IntegrationStatus
}

struct WaterMonthlyData {
    let label: String
    let unit: String
    let currency: String
    let currentConsumption: Double
    let currentCost: Double
    let estimatedCost: Bool
    let readings: [UtilityReading]
    let integration: IntegrationStatus
}

struct GasBillsData {
    let label: String
    let currency: String
    let currentAmount: Double
    let readings: [BillPoint]
    let integration: IntegrationStatus
}

struct GasMonthlyData {
    let label: String
    let unit: String
    let currency: String
    let currentConsumption: Double
    let currentCost: Double
    let estimatedCost: Bool
    let readings: [UtilityReading]
    let integration: IntegrationStatus
}

struct RestrictionsData: Decodable {
    struct BurnBan: Decodable {
        let active: Bool
        let county: String
        let label: String
    }

    struct WaterRestriction: Decodable {
        let stageLabel: String
    }

    let burnBan: BurnBan
    let water: WaterRestriction
    let fetchedAt: Date
}

struct CalendarEvent: Identifiable, Hashable, Decodable {
    let id: String
    let title: String
    let start: Date
    let end: Date?
    let source: String
}

enum ReminderPriority: String, CaseIterable, Codable {
    case high
    case medium
    case low

    var label: String {
        switch self {
        case .high: "Высокий"
        case .medium: "Средний"
        case .low: "Низкий"
        }
    }
}

struct Reminder: Identifiable, Hashable, Decodable {
    let id: String
    let title: String
    let dueDate: Date
    let priority: ReminderPriority
    let completed: Bool
}

enum NoteColor: String, CaseIterable, Codable {
    case yellow
    case blue
    case green
    case pink
}

struct Note: Identifiable, Hashable, Decodable {
    let id: String
    let title: String
    let content: String
    let color: NoteColor
    let updatedAt: Date
}

struct DashboardData {
    let electricityMonthly: ElectricityMonthlyData
    let electricityBills: ElectricityBillsData
    let electricityIntervals: ElectricityIntervalsData
    let electricityCurrent: ElectricityCurrentData
    let waterMonthly: WaterMonthlyData
    let waterBills: WaterBillsData
    let waterDaily: WaterDailyData
    let gasMonthly: GasMonthlyData
    let gasBills: GasBillsData
    let restrictions: RestrictionsData
    let calendar: [CalendarEvent]
    let reminders: [Reminder]
    let notes: [Note]
}

struct WidgetLayout {
    var order: [WidgetID]
    var visibility: [WidgetID: Bool]
}
