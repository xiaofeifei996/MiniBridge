import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var server: LocalAPIServer
    @StateObject private var config = ProviderSettings()

    var body: some View {
        NavigationStack {
            Form {
                Section("本地服务") {
                    HStack {
                        Circle()
                            .fill(server.isRunning ? .green : .gray)
                            .frame(width: 9, height: 9)
                        Text(server.isRunning ? "服务运行中" : "服务已停止")
                        Spacer()
                        Button(server.isRunning ? "停止" : "启动") {
                            server.isRunning ? server.stop() : server.start()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    LabeledContent("本地地址", value: "http://127.0.0.1:8765")
                    Text("目前仅提供本地健康检查；模型转发接口尚未接入。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section {
                    TextField("API Base URL", text: $config.openAIBaseURL)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                    TextField("模型名称，例如 gpt-4o", text: $config.openAIModel)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("API Key", text: $config.openAIKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("OpenAI 兼容 Provider")
                } footer: {
                    Text("填写服务商提供的 API 地址、模型名和密钥。密钥保存在 iPhone 钥匙串。")
                }

                Section {
                    TextField("API Base URL", text: $config.anthropicBaseURL)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                    TextField("模型名称", text: $config.anthropicModel)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("API Key", text: $config.anthropicKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("Anthropic 兼容 Provider")
                } footer: {
                    Text("仅填写明确授权你通过此客户端调用的 API。不要使用客户端身份伪装或绕过服务商限制。")
                }

                Section {
                    Button("保存配置") {
                        config.save()
                    }
                    if !config.statusMessage.isEmpty {
                        Text(config.statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("MiniBridge")
        }
    }
}
