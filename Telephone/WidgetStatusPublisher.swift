//  Publishes SIP registration state to the status widget. GPL-3.0, like Telephone.

import AppKit
import WidgetKit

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

    @objc func publish(identifier: String, name: String, state: Int) {
        guard let state = RegistrationStatus.State(rawValue: state) else { return }
        let account = RegistrationStatus.Account(id: identifier, name: name, state: state)
        if let index = status.accounts.firstIndex(where: { $0.id == identifier }) {
            status.accounts[index] = account
        } else {
            status.accounts.append(account)
        }
        commit()
    }

    @objc func remove(identifier: String) {
        status.accounts.removeAll { $0.id == identifier }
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
