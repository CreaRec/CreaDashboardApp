import SwiftUI

struct LocalRestrictionsCardView: View {
    let data: RestrictionsData

    var body: some View {
        DashboardCard {
            Text("Местные ограничения")
                .font(.subheadline.weight(.medium))
                .padding(.bottom, 12)

            VStack(alignment: .leading, spacing: 16) {
                restrictionRow(
                    icon: "flame.fill",
                    title: "Burn Ban (\(data.burnBan.county) County)",
                    label: data.burnBan.label,
                    isActive: data.burnBan.active
                )

                restrictionRow(
                    icon: "drop.fill",
                    title: "Вода (Pflugerville)",
                    label: data.water.stageLabel,
                    isActive: data.water.stageLabel.lowercased().contains("stage")
                )
            }
        }
    }

    @ViewBuilder
    private func restrictionRow(icon: String, title: String, label: String, isActive: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            StatusPill(text: label, style: isActive ? .warning : .success)
        }
    }
}

struct StatusPill: View {
    enum Style {
        case success
        case warning
        case danger
    }

    let text: String
    let style: Style

    var colors: (background: Color, foreground: Color) {
        switch style {
        case .success: (.green.opacity(0.15), .green)
        case .warning: (.yellow.opacity(0.2), .orange)
        case .danger: (.red.opacity(0.15), .red)
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(colors.foreground)
                .frame(width: 6, height: 6)
            Text(text)
                .font(.caption.weight(.medium))
        }
        .foregroundStyle(colors.foreground)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(colors.background)
        .clipShape(Capsule())
    }
}

struct RemindersListView: View {
    let reminders: [Reminder]

    var body: some View {
        DashboardCard {
            Label("Напоминания", systemImage: "bell.fill")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.bottom, 12)

            VStack(spacing: 8) {
                ForEach(reminders) { reminder in
                    HStack(spacing: 12) {
                        Image(systemName: reminder.completed ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(reminder.completed ? Color.green : Color.secondary.opacity(0.5))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(reminder.title)
                                .font(.subheadline)
                                .strikethrough(reminder.completed)
                                .foregroundStyle(reminder.completed ? .secondary : .primary)

                            Text("до \(DashboardFormatters.shortDate.string(from: reminder.dueDate))")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }

                        Spacer()

                        PriorityBadge(priority: reminder.priority)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}

struct PriorityBadge: View {
    let priority: ReminderPriority

    var colors: (background: Color, foreground: Color) {
        switch priority {
        case .high: (.red.opacity(0.15), .red)
        case .medium: (.yellow.opacity(0.2), .orange)
        case .low: (.gray.opacity(0.15), .secondary)
        }
    }

    var body: some View {
        Text(priority.label)
            .font(.caption2.weight(.medium))
            .foregroundStyle(colors.foreground)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(colors.background)
            .clipShape(Capsule())
    }
}

struct NotesPanelView: View {
    let notes: [Note]

    var body: some View {
        DashboardCard {
            Label("Заметки", systemImage: "note.text")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.bottom, 12)

            VStack(spacing: 12) {
                ForEach(notes) { note in
                    noteCard(note)
                }
            }
        }
    }

    @ViewBuilder
    private func noteCard(_ note: Note) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(note.title)
                .font(.subheadline.weight(.medium))

            Text(note.content)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(4)

            Text(DashboardFormatters.fullDate.string(from: note.updatedAt))
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(noteBackground(note.color))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(noteBorder(note.color), lineWidth: 1)
        }
    }

    private func noteBackground(_ color: NoteColor) -> Color {
        switch color {
        case .yellow: Color.yellow.opacity(0.12)
        case .blue: Color.blue.opacity(0.1)
        case .green: Color.green.opacity(0.1)
        case .pink: Color.pink.opacity(0.1)
        }
    }

    private func noteBorder(_ color: NoteColor) -> Color {
        switch color {
        case .yellow: Color.yellow.opacity(0.35)
        case .blue: Color.blue.opacity(0.3)
        case .green: Color.green.opacity(0.3)
        case .pink: Color.pink.opacity(0.3)
        }
    }
}
