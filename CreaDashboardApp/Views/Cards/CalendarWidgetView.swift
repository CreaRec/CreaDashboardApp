import SwiftUI

struct CalendarWidgetView: View {
    let events: [CalendarEvent]

    @State private var displayedMonth: Date
    @State private var selectedDay: SelectedDay?

    private let calendar = Calendar.current
    private let weekdays = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]

    init(events: [CalendarEvent]) {
        self.events = events
        _displayedMonth = State(initialValue: Calendar.current.startOfDay(for: Date()))
    }

    var body: some View {
        DashboardCard {
            HStack {
                Label("Календарь", systemImage: "calendar")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)

                Spacer()

                HStack(spacing: 12) {
                    Button {
                        shiftMonth(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                    }

                    Text(monthTitle)
                        .font(.subheadline.weight(.medium))
                        .frame(minWidth: 120)

                    Button {
                        shiftMonth(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                }
                .buttonStyle(.plain)
                .foregroundStyle(.primary)
            }
            .padding(.bottom, 12)

            Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                GridRow {
                    ForEach(weekdays, id: \.self) { day in
                        Text(day)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }

                ForEach(weekRows, id: \.self) { week in
                    GridRow {
                        ForEach(week, id: \.self) { day in
                            if let day {
                                dayCell(day)
                            } else {
                                Color.clear.frame(height: 44)
                            }
                        }
                    }
                }
            }
            .padding(.bottom, 12)

            VStack(alignment: .leading, spacing: 8) {
                Text("Ближайшие события")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)

                ForEach(upcomingEvents.prefix(3)) { event in
                    HStack(alignment: .top, spacing: 8) {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 8, height: 8)
                            .padding(.top, 5)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.title)
                                .font(.subheadline)
                                .lineLimit(1)

                            Text("\(DashboardFormatters.shortDate.string(from: event.start)) · \(DashboardFormatters.time.string(from: event.start))")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
        .sheet(item: $selectedDay) { selection in
            DayEventsSheet(day: selection.date, events: eventsForDay(selection.date))
        }
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: displayedMonth).capitalized
    }

    private var daysInMonth: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth),
              let range = calendar.range(of: .day, in: .month, for: displayedMonth) else {
            return []
        }

        let firstWeekday = calendar.component(.weekday, from: monthInterval.start)
        let leadingEmpty = (firstWeekday + 5) % 7

        var days: [Date?] = Array(repeating: nil, count: leadingEmpty)
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: monthInterval.start) {
                days.append(date)
            }
        }
        return days
    }

    private var weekRows: [[Date?]] {
        stride(from: 0, to: daysInMonth.count, by: 7).map { start in
            let end = min(start + 7, daysInMonth.count)
            var week = Array(daysInMonth[start..<end])
            while week.count < 7 {
                week.append(nil)
            }
            return week
        }
    }

    private func dayCell(_ day: Date) -> some View {
        let hasEvents = !eventsForDay(day).isEmpty
        let isToday = calendar.isDateInToday(day)

        return Button {
            selectedDay = SelectedDay(date: day)
        } label: {
            VStack(spacing: 4) {
                Text("\(calendar.component(.day, from: day))")
                    .font(.subheadline)
                    .fontWeight(isToday ? .bold : .regular)
                    .foregroundStyle(isToday ? .white : .primary)
                    .frame(width: 32, height: 32)
                    .background(isToday ? Color.blue : Color.clear)
                    .clipShape(Circle())

                Circle()
                    .fill(hasEvents ? Color.blue : Color.clear)
                    .frame(width: 5, height: 5)
            }
            .frame(height: 44)
        }
        .buttonStyle(.plain)
    }

    private func shiftMonth(by value: Int) {
        if let newMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) {
            displayedMonth = newMonth
        }
    }

    private func eventsForDay(_ day: Date) -> [CalendarEvent] {
        events.filter { calendar.isDate($0.start, inSameDayAs: day) }
            .sorted { $0.start < $1.start }
    }

    private var upcomingEvents: [CalendarEvent] {
        events.filter { $0.start >= Date() }
            .sorted { $0.start < $1.start }
    }
}

private struct SelectedDay: Identifiable {
    let date: Date
    var id: TimeInterval { date.timeIntervalSinceReferenceDate }
}

struct DayEventsSheet: View {
    let day: Date
    let events: [CalendarEvent]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(events) { event in
                VStack(alignment: .leading, spacing: 4) {
                    Text(event.title)
                        .font(.headline)
                    Text("\(DashboardFormatters.time.string(from: event.start))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            .navigationTitle(DashboardFormatters.fullDate.string(from: day))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
