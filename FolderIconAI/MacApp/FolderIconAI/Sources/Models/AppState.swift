import SwiftUI
import Security

@MainActor
class AppState: ObservableObject {
    @Published var openAIAPIKey: String = ""
    @Published var selectedFolder: URL?
    @Published var isProcessing: Bool = false
    @Published var error: String?

    private let keychainService = "com.foldericon.ai"
    private let apiKeyAccount = "openai-api-key"

    init() {
        loadAPIKey()
    }

    // MARK: - Keychain Operations

    func saveAPIKey(_ key: String) {
        openAIAPIKey = key

        let data = key.data(using: .utf8)!

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: apiKeyAccount,
            kSecValueData as String: data
        ]

        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    func loadAPIKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: apiKeyAccount,
            kSecReturnData as String: true
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecSuccess,
           let data = result as? Data,
           let key = String(data: data, encoding: .utf8) {
            openAIAPIKey = key
        }
    }

    func deleteAPIKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: apiKeyAccount
        ]

        SecItemDelete(query as CFDictionary)
        openAIAPIKey = ""
    }
}
