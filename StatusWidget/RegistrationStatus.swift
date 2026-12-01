//  Shared by the app and the widget extension. GPL-3.0, like Telephone.

import Foundation

struct RegistrationStatus: Codable {
    enum State: Int, Codable {
        case offline, connecting, registered, unavailable
    }

    struct Account: Codable, Identifiable {
        let id: String
        var name: String
        var state: State
    }

    var accounts: [Account] = []
    var isAppRunning = false
    var updated = Date()

    private static let key = "registrationStatus"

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
