//
//  TokenStore.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Security

/// Guarda el JWT de sesión en el Keychain.
final class TokenStore {
    static let shared = TokenStore()

    private let service = "com.vacones.ai.auth"
    private let account = "jwt"

    var token: String? {
        get { read() }
        set { newValue == nil ? delete() : save(newValue!) }
    }

    var hasToken: Bool { token != nil }

    func clear() { token = nil }

    private var baseQuery: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    private func save(_ value: String) {
        delete()
        var query = baseQuery
        query[kSecValueData as String] = Data(value.utf8)
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(query as CFDictionary, nil)
    }

    private func read() -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func delete() {
        SecItemDelete(baseQuery as CFDictionary)
    }
}
