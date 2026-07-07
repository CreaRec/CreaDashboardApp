import Foundation

enum DashboardFormatters {
    static let russianLocale = Locale(identifier: "ru_RU")

    static let weekdayDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = russianLocale
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        return formatter
    }()

    static let time: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = russianLocale
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    static let timeWithSeconds: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = russianLocale
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }()

    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = russianLocale
        formatter.dateFormat = "d MMM"
        return formatter
    }()

    static let fullDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = russianLocale
        formatter.dateFormat = "d MMMM yyyy"
        return formatter
    }()

    static func usd(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(amount)"
    }

    static func number(_ value: Double, maximumFractionDigits: Int = 1) -> String {
        let formatter = NumberFormatter()
        formatter.locale = russianLocale
        formatter.maximumFractionDigits = maximumFractionDigits
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    private static let monthLabels = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ]

    static func formatMonthLabel(_ monthDate: String) -> String {
        let pattern = /^(\d{4})-(\d{2})/
        guard let match = monthDate.firstMatch(of: pattern),
              let month = Int(match.2),
              month >= 1, month <= 12 else {
            return monthDate
        }
        return monthLabels[month - 1]
    }
}
