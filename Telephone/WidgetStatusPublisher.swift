//
//  WidgetStatusPublisher.swift
//  Telephone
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

import AppKit
import WidgetKit

/// Publishes the registration state of each account to the status widget.
@MainActor
@objc final class WidgetStatusPublisher: NSObject {
    @objc static let shared = WidgetStatusPublisher()

    private var status = RegistrationStatus(isAppRunning: true)

    private override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self, selector: #selector(applicationWillTerminate), name: NSApplication.willTerminateNotification, object: nil
        )
    }

    /// - Parameter state: A raw value of `RegistrationStatus.State`.
    @objc func publish(identifier: String, name: String, state: Int) {
        guard let state = RegistrationStatus.State(rawValue: state) else { return }
        status.update(RegistrationStatus.Account(id: identifier, name: name, state: state))
        commit()
    }

    @objc func remove(identifier: String) {
        status.removeAccount(id: identifier)
        commit()
    }

    @objc private func applicationWillTerminate() {
        status.isAppRunning = false
        commit()
    }

    private func commit() {
        status.updated = Date()
        status.save()
        WidgetCenter.shared.reloadAllTimelines()
    }
}
