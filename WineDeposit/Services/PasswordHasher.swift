import CryptoKit
import Foundation

enum PasswordHasher {
    static func hash(_ value: String) -> String {
        let digest = SHA256.hash(data: Data(value.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func verify(_ value: String, against hash: String) -> Bool {
        PasswordHasher.hash(value) == hash
    }
}
