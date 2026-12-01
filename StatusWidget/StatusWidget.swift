//  Small widget showing the registration state of each SIP account. GPL-3.0, like Telephone.

import SwiftUI
import WidgetKit

struct StatusEntry: TimelineEntry {
    let date: Date
    let status: RegistrationStatus
}

struct StatusProvider: TimelineProvider {
    func placeholder(in context: Context) -> StatusEntry {
        StatusEntry(date: Date(), status: RegistrationStatus())
    }

    func getSnapshot(in context: Context, completion: @escaping (StatusEntry) -> Void) {
        completion(StatusEntry(date: Date(), status: .load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StatusEntry>) -> Void) {
        let entry = StatusEntry(date: Date(), status: .load())
        completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(15 * 60))))
    }
}

struct StatusView: View {
    let status: RegistrationStatus

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ramais").font(.headline)
            if status.accounts.isEmpty {
                Text("Abra o Telephone").font(.caption).foregroundStyle(.secondary)
            }
            ForEach(status.accounts.prefix(4)) { account in
                HStack(spacing: 6) {
                    Image(systemName: symbol(account.state))
                        .foregroundStyle(color(account.state))
                        .widgetAccentable()
                    Text(account.name).font(.caption).lineLimit(1).truncationMode(.middle)
                }
            }
            Spacer(minLength: 0)
            Group {
                if status.isAppRunning {
                    Text("Atualizado \(status.updated, style: .time)")
                } else {
                    Text("Telephone fechado")
                }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // Shapes differ so the state stays readable when the desktop renders widgets without color.
    private func symbol(_ state: RegistrationStatus.State) -> String {
        guard status.isAppRunning else { return "circle" }
        switch state {
        case .registered: return "checkmark.circle.fill"
        case .connecting: return "arrow.triangle.2.circlepath"
        case .unavailable: return "xmark.circle.fill"
        case .offline: return "circle"
        }
    }

    private func color(_ state: RegistrationStatus.State) -> Color {
        guard status.isAppRunning else { return .gray }
        switch state {
        case .registered: return .green
        case .connecting: return .yellow
        case .unavailable: return .red
        case .offline: return .gray
        }
    }
}

@main
struct StatusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "RegistrationStatus", provider: StatusProvider()) { entry in
            StatusView(status: entry.status).containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("Ramais do Telephone")
        .description("Mostra o registro SIP de cada conta.")
        .supportedFamilies([.systemSmall])
    }
}
