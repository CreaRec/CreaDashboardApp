import Foundation

enum MockDashboardData {
    private static let connected = IntegrationStatus(
        connected: true,
        syncStatus: .success,
        syncError: nil
    )

    static let sample = DashboardData(
        electricityMonthly: ElectricityMonthlyData(
            label: "Электричество",
            unit: "kWh",
            currency: "USD",
            currentConsumption: 842,
            currentCost: 118.45,
            estimatedCost: true,
            readings: [
                UtilityReading(month: "Jan", consumption: 620, cost: 89.20),
                UtilityReading(month: "Feb", consumption: 580, cost: 82.10),
                UtilityReading(month: "Mar", consumption: 510, cost: 74.30),
                UtilityReading(month: "Apr", consumption: 690, cost: 96.50),
                UtilityReading(month: "May", consumption: 780, cost: 108.90),
                UtilityReading(month: "Jun", consumption: 842, cost: 118.45),
            ],
            integration: connected
        ),
        electricityBills: ElectricityBillsData(
            label: "Электричество",
            currency: "USD",
            currentAmount: 142.67,
            readings: [
                BillPoint(month: "Jan", amount: 98.40),
                BillPoint(month: "Feb", amount: 91.20),
                BillPoint(month: "Mar", amount: 86.75),
                BillPoint(month: "Apr", amount: 112.30),
                BillPoint(month: "May", amount: 128.90),
                BillPoint(month: "Jun", amount: 142.67),
            ],
            integration: connected
        ),
        electricityIntervals: ElectricityIntervalsData(
            date: "Сегодня",
            unit: "kWh",
            readings: intervalReadings(),
            integration: connected
        ),
        electricityCurrent: ElectricityCurrentData(
            unit: "kWh",
            readingKwh: 24_817.4,
            readAt: Date().addingTimeInterval(-3600),
            esiid: "1044372…",
            integration: connected
        ),
        waterMonthly: WaterMonthlyData(
            label: "Вода",
            unit: "gal",
            currency: "USD",
            currentConsumption: 4_280,
            currentCost: 38.90,
            estimatedCost: false,
            readings: [
                UtilityReading(month: "Jan", consumption: 3_100, cost: 29.40),
                UtilityReading(month: "Feb", consumption: 2_980, cost: 28.10),
                UtilityReading(month: "Mar", consumption: 3_450, cost: 31.80),
                UtilityReading(month: "Apr", consumption: 3_920, cost: 35.20),
                UtilityReading(month: "May", consumption: 4_050, cost: 36.70),
                UtilityReading(month: "Jun", consumption: 4_280, cost: 38.90),
            ],
            integration: connected
        ),
        waterBills: WaterBillsData(
            label: "Вода",
            currency: "USD",
            currentAmount: 41.25,
            readings: [
                BillPoint(month: "Jan", amount: 31.10),
                BillPoint(month: "Feb", amount: 29.80),
                BillPoint(month: "Mar", amount: 33.50),
                BillPoint(month: "Apr", amount: 37.90),
                BillPoint(month: "May", amount: 39.40),
                BillPoint(month: "Jun", amount: 41.25),
            ],
            integration: connected
        ),
        waterDaily: WaterDailyData(
            month: "Июнь 2026",
            unit: "gal",
            readings: dailyWaterReadings(),
            integration: connected
        ),
        gasMonthly: GasMonthlyData(
            label: "Газ",
            unit: "CCF",
            currency: "USD",
            currentConsumption: 18,
            currentCost: 24.60,
            estimatedCost: false,
            readings: [
                UtilityReading(month: "Jan", consumption: 42, cost: 58.20),
                UtilityReading(month: "Feb", consumption: 38, cost: 52.40),
                UtilityReading(month: "Mar", consumption: 28, cost: 39.10),
                UtilityReading(month: "Apr", consumption: 14, cost: 19.80),
                UtilityReading(month: "May", consumption: 16, cost: 21.90),
                UtilityReading(month: "Jun", consumption: 18, cost: 24.60),
            ],
            integration: connected
        ),
        gasBills: GasBillsData(
            label: "Газ",
            currency: "USD",
            currentAmount: 26.15,
            readings: [
                BillPoint(month: "Jan", amount: 61.40),
                BillPoint(month: "Feb", amount: 55.80),
                BillPoint(month: "Mar", amount: 41.20),
                BillPoint(month: "Apr", amount: 22.10),
                BillPoint(month: "May", amount: 23.90),
                BillPoint(month: "Jun", amount: 26.15),
            ],
            integration: connected
        ),
        restrictions: RestrictionsData(
            burnBan: .init(
                active: false,
                county: "Travis",
                label: "Нет ограничений"
            ),
            water: .init(stageLabel: "Stage 1 — Voluntary"),
            fetchedAt: Date().addingTimeInterval(-7200)
        ),
        calendar: calendarEvents(),
        reminders: reminders(),
        notes: notes()
    )

    static let defaultLayout = WidgetLayout(
        order: WidgetID.allCases,
        visibility: Dictionary(uniqueKeysWithValues: WidgetID.allCases.map { ($0, true) })
    )

    private static func intervalReadings() -> [ElectricityIntervalPoint] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        return (0..<24).map { hour in
            let timestamp = calendar.date(byAdding: .hour, value: hour, to: startOfDay) ?? startOfDay
            let base = sin(Double(hour) / 24 * .pi * 2) * 0.8 + 1.2
            let peak = hour >= 14 && hour <= 20 ? 1.8 : 1.0
            return ElectricityIntervalPoint(timestamp: timestamp, kwh: base * peak)
        }
    }

    private static func dailyWaterReadings() -> [WaterDailyPoint] {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        formatter.locale = Locale(identifier: "ru_RU")

        let calendar = Calendar.current
        return (1...14).map { day in
            let date = calendar.date(byAdding: .day, value: -14 + day, to: Date()) ?? Date()
            let gallons = 120 + Double(day * 7) + Double((day % 5) * 3 - 6)
            return WaterDailyPoint(date: formatter.string(from: date), gallons: gallons)
        }
    }

    private static func calendarEvents() -> [CalendarEvent] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        func event(dayOffset: Int, hour: Int, minute: Int, title: String) -> CalendarEvent {
            let start = calendar.date(
                byAdding: .day,
                value: dayOffset,
                to: calendar.date(bySettingHour: hour, minute: minute, second: 0, of: today) ?? today
            ) ?? today
            return CalendarEvent(
                id: UUID().uuidString,
                title: title,
                start: start,
                end: start.addingTimeInterval(3600),
                source: "apple"
            )
        }

        return [
            event(dayOffset: 0, hour: 10, minute: 0, title: "Созвон с бухгалтерией"),
            event(dayOffset: 0, hour: 18, minute: 30, title: "Тренировка"),
            event(dayOffset: 1, hour: 9, minute: 0, title: "Стоматолог"),
            event(dayOffset: 2, hour: 14, minute: 0, title: "Доставка мебели"),
            event(dayOffset: 4, hour: 11, minute: 30, title: "Родительское собрание"),
            event(dayOffset: 6, hour: 19, minute: 0, title: "Ужин с друзьями"),
        ]
    }

    private static func reminders() -> [Reminder] {
        let calendar = Calendar.current
        func due(daysFromNow: Int) -> Date {
            calendar.date(byAdding: .day, value: daysFromNow, to: Date()) ?? Date()
        }

        return [
            Reminder(id: "1", title: "Оплатить счёт за электричество", dueDate: due(daysFromNow: 2), priority: .high, completed: false),
            Reminder(id: "2", title: "Заказать фильтр для воды", dueDate: due(daysFromNow: 5), priority: .medium, completed: false),
            Reminder(id: "3", title: "Проверить датчик дыма", dueDate: due(daysFromNow: 7), priority: .low, completed: false),
            Reminder(id: "4", title: "Подготовить документы", dueDate: due(daysFromNow: -1), priority: .high, completed: true),
        ]
    }

    private static func notes() -> [Note] {
        let calendar = Calendar.current
        func updated(daysAgo: Int) -> Date {
            calendar.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
        }

        return [
            Note(
                id: "1",
                title: "Покупки",
                content: "Молоко, яйца, хлеб, кофе, бумага для принтера",
                color: .yellow,
                updatedAt: updated(daysAgo: 1)
            ),
            Note(
                id: "2",
                title: "Wi-Fi",
                content: "SSID: HomeNet\nПароль в Keychain",
                color: .blue,
                updatedAt: updated(daysAgo: 12)
            ),
            Note(
                id: "3",
                title: "Сад",
                content: "Поливать газон по вторникам и пятницам",
                color: .green,
                updatedAt: updated(daysAgo: 3)
            ),
            Note(
                id: "4",
                title: "Идеи для дашборда",
                content: "Добавить виджет погоды и уведомления о burn ban",
                color: .pink,
                updatedAt: updated(daysAgo: 0)
            ),
        ]
    }
}
