import Foundation
import Combine
import CryptoKit

final class SecretStore: ObservableObject {
    @Published var isUnlocked = false

    static let defaultPIN = "2580"

    private let defaults = UserDefaults.standard
    private let pinHashKey = "nb.secret.pinHash"
    private let pinSaltKey = "nb.secret.pinSalt"

    init() {
        if defaults.string(forKey: pinHashKey) == nil {
            setPIN(Self.defaultPIN)
        }
    }

    func verify(_ pin: String) -> Bool {
        guard
            let storedHash = defaults.string(forKey: pinHashKey),
            let salt = defaults.string(forKey: pinSaltKey)
        else {
            return false
        }
        return storedHash == Self.hash(pin, salt: salt)
    }

    func setPIN(_ pin: String) {
        let salt = UUID().uuidString
        defaults.set(salt, forKey: pinSaltKey)
        defaults.set(Self.hash(pin, salt: salt), forKey: pinHashKey)
    }

    private static func hash(_ pin: String, salt: String) -> String {
        let data = Data("\(salt):\(pin)".utf8)
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
