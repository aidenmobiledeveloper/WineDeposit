import Foundation
import Security

protocol KeychainServicing {
    func save(_ data: Data, account: String) throws
    func read(account: String) throws -> Data?
    func delete(account: String) throws
}

enum KeychainError: LocalizedError {
    case unexpectedStatus(OSStatus)

    var errorDescription: String? {
        switch self {
        case .unexpectedStatus(let status):
            "Keychain 操作失敗（\(status)）"
        }
    }
}

struct KeychainService: KeychainServicing {
    private let service = Bundle.main.bundleIdentifier ?? "LocalWineDeposit"

    func save(_ data: Data, account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)

        var attributes = query
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        let status = SecItemAdd(attributes as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.unexpectedStatus(status)
        }
    }

    func read(account: String) throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess else {
            throw KeychainError.unexpectedStatus(status)
        }
        return result as? Data
    }

    func delete(account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unexpectedStatus(status)
        }
    }
}

struct MasterPasswordStore {
    private let keychain: KeychainServicing
    private let account = "manager.master-password.sha256"

    init(keychain: KeychainServicing = KeychainService()) {
        self.keychain = keychain
    }

    func set(_ password: String) throws {
        try keychain.save(Data(PasswordHasher.hash(password).utf8), account: account)
    }

    func verify(_ password: String) -> Bool {
        guard let data = try? keychain.read(account: account),
              let storedHash = String(data: data, encoding: .utf8) else {
            return false
        }
        return PasswordHasher.verify(password, against: storedHash)
    }

    var isConfigured: Bool {
        (try? keychain.read(account: account)) != nil
    }
}
