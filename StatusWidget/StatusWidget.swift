//
//  StatusWidget.swift
//  StatusWidget
//
//  Copyright © 2026 Telephone status widget contributors
//
//  Telephone is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  Telephone is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//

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

    // The app reloads the timeline on every state change. The periodic refresh is only a fallback.
    func getTimeline(in context: Context, completion: @escaping (Timeline<StatusEntry>) -> Void) {
        let entry = StatusEntry(date: Date(), status: .load())
        completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(15 * 60))))
    }
}

struct StatusView: View {
    let status: RegistrationStatus

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Accounts").font(.headline)
            if status.accounts.isEmpty {
                Text("Open Telephone").font(.caption).foregroundStyle(.secondary)
            }
            ForEach(status.accounts.prefix(4)) { account in
                HStack(spacing: 6) {
                    Image(systemName: symbol(account.state))
                        .foregroundStyle(color(account.state))
                        .widgetAccentable()
                    Text(verbatim: account.name).font(.caption).lineLimit(1).truncationMode(.middle)
                }
            }
            Spacer(minLength: 0)
            HStack(spacing: 3) {
                if status.isAppRunning {
                    Text("Updated")
                    Text(status.updated, style: .time)
                } else {
                    Text("Telephone is not running")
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
        .configurationDisplayName("Telephone Accounts")
        .description("Shows the SIP registration state of each account.")
        .supportedFamilies([.systemSmall])
    }
}
