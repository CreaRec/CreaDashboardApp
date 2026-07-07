import SwiftUI

struct DashboardHeaderView: View {
    @ObservedObject var viewModel: DashboardViewModel
    @Binding var showWidgetPanel: Bool

    var body: some View {
        ZStack(alignment: .topTrailing) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("CreaDashboard")
                        .font(.title2.weight(.semibold))

                    Text("Домашний dashboard")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                HStack(spacing: 16) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(viewModel.isRefreshing ? Color.orange : Color.green)
                            .frame(width: 8, height: 8)
                            .opacity(viewModel.isRefreshing ? 0.9 : 1)

                        Text(refreshStatusText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        showWidgetPanel.toggle()
                    } label: {
                        Label("Виджеты", systemImage: "slider.horizontal.3")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(DashboardFormatters.weekdayDate.string(from: viewModel.now).capitalized)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.primary)

                        Text(DashboardFormatters.time.string(from: viewModel.now))
                            .font(.system(size: 28, weight: .light, design: .rounded))
                            .monospacedDigit()
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)

            if showWidgetPanel {
                WidgetVisibilityPanel(viewModel: viewModel)
                    .padding(.top, 72)
                    .padding(.trailing, 24)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color(.systemBackground))
        .overlay(alignment: .bottom) {
            Divider()
        }
        .animation(.easeInOut(duration: 0.15), value: showWidgetPanel)
    }

    private var refreshStatusText: String {
        if viewModel.isRefreshing {
            return "Обновление..."
        }

        if let lastUpdatedAt = viewModel.lastUpdatedAt {
            return "Обновлено \(DashboardFormatters.timeWithSeconds.string(from: lastUpdatedAt))"
        }

        return "Загрузка..."
    }
}

struct WidgetVisibilityPanel: View {
    @ObservedObject var viewModel: DashboardViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Видимость виджетов")
                .font(.subheadline.weight(.medium))

            if viewModel.isLayoutLoading {
                Text("Загрузка настроек...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 8) {
                ForEach(WidgetID.allCases) { widget in
                    Toggle(isOn: Binding(
                        get: { viewModel.layout.visibility[widget] ?? true },
                        set: { viewModel.setVisibility(for: widget, visible: $0) }
                    )) {
                        Text(widget.label)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .disabled(viewModel.isLayoutLoading)
                }
            }
        }
        .padding(16)
        .frame(width: 288)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color(.separator).opacity(0.35), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
    }
}
