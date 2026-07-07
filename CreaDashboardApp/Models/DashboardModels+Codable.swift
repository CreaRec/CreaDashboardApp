import Foundation

enum UtilityType: String, Codable, CaseIterable {
    case electricity
    case water
    case gas
}

struct UtilityData: Decodable {
    let type: UtilityType
    let label: String
    let unit: String
    let currency: String
    let connected: Bool
    let currentConsumption: Double
    let currentCost: Double
    let readings: [UtilityReading]
}

typealias UtilitiesMap = [UtilityType: UtilityData]

extension IntegrationStatus {
    static func decode<K: CodingKey>(
        from container: KeyedDecodingContainer<K>,
        connected: K,
        syncStatus: K,
        syncError: K
    ) throws -> IntegrationStatus {
        IntegrationStatus(
            connected: try container.decode(Bool.self, forKey: connected),
            syncStatus: try container.decodeIfPresent(SyncStatus.self, forKey: syncStatus),
            syncError: try container.decodeIfPresent(String.self, forKey: syncError)
        )
    }
}

extension ElectricityMonthlyData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case label, unit, currency, currentConsumption, currentCost, estimatedCost, readings
        case connected, syncStatus, syncError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        label = try container.decode(String.self, forKey: .label)
        unit = try container.decode(String.self, forKey: .unit)
        currency = try container.decode(String.self, forKey: .currency)
        currentConsumption = try container.decode(Double.self, forKey: .currentConsumption)
        currentCost = try container.decode(Double.self, forKey: .currentCost)
        estimatedCost = try container.decode(Bool.self, forKey: .estimatedCost)
        readings = try container.decode([UtilityReading].self, forKey: .readings)
        integration = try IntegrationStatus.decode(
            from: container,
            connected: .connected,
            syncStatus: .syncStatus,
            syncError: .syncError
        )
    }
}

extension ElectricityBillsData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case label, currency, currentAmount, readings
        case connected, syncStatus, syncError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        label = try container.decode(String.self, forKey: .label)
        currency = try container.decode(String.self, forKey: .currency)
        currentAmount = try container.decode(Double.self, forKey: .currentAmount)
        readings = try container.decode([BillPoint].self, forKey: .readings)
        integration = try IntegrationStatus.decode(
            from: container,
            connected: .connected,
            syncStatus: .syncStatus,
            syncError: .syncError
        )
    }
}

extension ElectricityIntervalPoint: Decodable {
    private enum CodingKeys: String, CodingKey {
        case timestamp
        case kwh
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        kwh = try container.decode(Double.self, forKey: .kwh)
    }
}

extension ElectricityIntervalsData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case date, unit, readings
        case connected, syncStatus, syncError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        date = try container.decode(String.self, forKey: .date)
        unit = try container.decode(String.self, forKey: .unit)
        readings = try container.decode([ElectricityIntervalPoint].self, forKey: .readings)
        integration = try IntegrationStatus.decode(
            from: container,
            connected: .connected,
            syncStatus: .syncStatus,
            syncError: .syncError
        )
    }
}

extension ElectricityCurrentData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case unit, readingKwh, readAt, esiid
        case connected, syncStatus, syncError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        unit = try container.decode(String.self, forKey: .unit)
        readingKwh = try container.decodeIfPresent(Double.self, forKey: .readingKwh)
        readAt = try container.decodeIfPresent(Date.self, forKey: .readAt)
        esiid = try container.decodeIfPresent(String.self, forKey: .esiid)
        integration = try IntegrationStatus.decode(
            from: container,
            connected: .connected,
            syncStatus: .syncStatus,
            syncError: .syncError
        )
    }
}

extension WaterDailyData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case month, unit, readings
        case connected, syncStatus, syncError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        month = try container.decode(String.self, forKey: .month)
        unit = try container.decode(String.self, forKey: .unit)
        readings = try container.decode([WaterDailyPoint].self, forKey: .readings)
        integration = try IntegrationStatus.decode(
            from: container,
            connected: .connected,
            syncStatus: .syncStatus,
            syncError: .syncError
        )
    }
}

extension WaterBillsData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case label, currency, currentAmount, readings
        case connected, syncStatus, syncError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        label = try container.decode(String.self, forKey: .label)
        currency = try container.decode(String.self, forKey: .currency)
        currentAmount = try container.decode(Double.self, forKey: .currentAmount)
        readings = try container.decode([BillPoint].self, forKey: .readings)
        integration = try IntegrationStatus.decode(
            from: container,
            connected: .connected,
            syncStatus: .syncStatus,
            syncError: .syncError
        )
    }
}

extension WaterMonthlyData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case label, unit, currency, currentConsumption, currentCost, estimatedCost, readings
        case connected, syncStatus, syncError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        label = try container.decode(String.self, forKey: .label)
        unit = try container.decode(String.self, forKey: .unit)
        currency = try container.decode(String.self, forKey: .currency)
        currentConsumption = try container.decode(Double.self, forKey: .currentConsumption)
        currentCost = try container.decode(Double.self, forKey: .currentCost)
        estimatedCost = try container.decode(Bool.self, forKey: .estimatedCost)
        readings = try container.decode([UtilityReading].self, forKey: .readings)
        integration = try IntegrationStatus.decode(
            from: container,
            connected: .connected,
            syncStatus: .syncStatus,
            syncError: .syncError
        )
    }
}

extension GasBillsData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case label, currency, currentAmount, readings
        case connected, syncStatus, syncError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        label = try container.decode(String.self, forKey: .label)
        currency = try container.decode(String.self, forKey: .currency)
        currentAmount = try container.decode(Double.self, forKey: .currentAmount)
        readings = try container.decode([BillPoint].self, forKey: .readings)
        integration = try IntegrationStatus.decode(
            from: container,
            connected: .connected,
            syncStatus: .syncStatus,
            syncError: .syncError
        )
    }
}

extension GasMonthlyData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case label, unit, currency, currentConsumption, currentCost, estimatedCost, readings
        case connected, syncStatus, syncError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        label = try container.decode(String.self, forKey: .label)
        unit = try container.decode(String.self, forKey: .unit)
        currency = try container.decode(String.self, forKey: .currency)
        currentConsumption = try container.decode(Double.self, forKey: .currentConsumption)
        currentCost = try container.decode(Double.self, forKey: .currentCost)
        estimatedCost = try container.decode(Bool.self, forKey: .estimatedCost)
        readings = try container.decode([UtilityReading].self, forKey: .readings)
        integration = try IntegrationStatus.decode(
            from: container,
            connected: .connected,
            syncStatus: .syncStatus,
            syncError: .syncError
        )
    }
}

extension WidgetLayout: Codable {
    private struct Payload: Codable {
        let order: [WidgetID]
        let visibility: [String: Bool]
    }

    init(from decoder: Decoder) throws {
        let payload = try Payload(from: decoder)
        order = payload.order
        visibility = Dictionary(
            uniqueKeysWithValues: payload.visibility.compactMap { key, value in
                guard let widgetID = WidgetID(rawValue: key) else { return nil }
                return (widgetID, value)
            }
        )
    }

    func encode(to encoder: Encoder) throws {
        let fullVisibility = WidgetLayout.buildFullVisibility(visibility)
        let payload = Payload(
            order: order,
            visibility: Dictionary(uniqueKeysWithValues: fullVisibility.map { ($0.key.rawValue, $0.value) })
        )
        try payload.encode(to: encoder)
    }

    static func buildFullVisibility(_ visibility: [WidgetID: Bool]) -> [WidgetID: Bool] {
        Dictionary(uniqueKeysWithValues: WidgetID.allCases.map { widget in
            (widget, visibility[widget] ?? true)
        })
    }

    var isLoaded: Bool {
        order.count == WidgetID.allCases.count
    }
}
