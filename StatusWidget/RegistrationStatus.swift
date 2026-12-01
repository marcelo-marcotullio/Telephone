//
//  RegistrationStatus.swift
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

import Foundation

/// Registration state of the SIP accounts, shared between the app and the status widget through an App Group.
struct RegistrationStatus: Codable, Equatable {
    enum State: Int, Codable {
        case offline, connecting, registered, unavailable
    }

    struct Account: Codable, Equatable, Identifiable {
        let id: String
        var name: String
        var state: State
    }

    var accounts: [Account] = []
    var isAppRunning = false
    var updated = Date()

    /// Replaces the account with the same identifier, keeping its position, or appends a new one.
    mutating func update(_ account: Account) {
        if let index = accounts.firstIndex(where: { $0.id == account.id }) {
            accounts[index] = account
        } else {
            accounts.append(account)
        }
    }

    mutating func removeAccount(id: String) {
        accounts.removeAll { $0.id == id }
    }
}

extension RegistrationStatus {
    private static let key = "registrationStatus"

    /// The App Group name comes from Info.plist, where the build expands the team identifier prefix.
    private static var defaults: UserDefaults? {
        (Bundle.main.object(forInfoDictionaryKey: "StatusAppGroup") as? String).flatMap(UserDefaults.init(suiteName:))
    }

    static func load() -> RegistrationStatus {
        defaults?.data(forKey: key).flatMap { try? JSONDecoder().decode(RegistrationStatus.self, from: $0) }
            ?? RegistrationStatus()
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        Self.defaults?.set(data, forKey: Self.key)
    }
}
