import Foundation
import Combine

@MainActor
final class ProviderSettings: ObservableObject {
    @Published var openAIBaseURL = UserDefaults.standard.string(forKey: "openAIBaseURL") ?? ""
    @Published var openAIModel = UserDefaults.standard.string(forKey: "openAIModel") ?? ""
    @Published var anthropicBaseURL = UserDefaults.standard.string(forKey: "anthropicBaseURL") ?? ""
    @Published var anthropicModel = UserDefaults.standard.string(forKey: "anthropicModel") ?? ""
    @Published var openAIKey = ""
    @Published var anthropicKey = ""
    @Published var statusMessage = ""

    private let keychainService = "app.minibridge.ios.providers"

    init() {
        openAIKey = (try? KeychainStore.read(service: keychainService, account: "openai")) ?? ""
        anthropicKey = (try? KeychainStore.read(service: keychainService, account: "anthropic")) ?? ""
    }

    func save() {
        UserDefaults.standard.set(openAIBaseURL.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "openAIBaseURL")
        UserDefaults.standard.set(openAIModel.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "openAIModel")
        UserDefaults.standard.set(anthropicBaseURL.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "anthropicBaseURL")
        UserDefaults.standard.set(anthropicModel.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "anthropicModel")

        do {
            try storeKey(openAIKey, account: "openai")
            try storeKey(anthropicKey, account: "anthropic")
            statusMessage = "配置已保存在本机"
        } catch {
            statusMessage = "密钥保存失败：\(error.localizedDescription)"
        }
    }

    private func storeKey(_ value: String, account: String) throws {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            KeychainStore.delete(service: keychainService, account: account)
        } else {
            try KeychainStore.save(trimmed, service: keychainService, account: account)
        }
    }
}
