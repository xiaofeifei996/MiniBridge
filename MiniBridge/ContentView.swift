import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var server: LocalAPIServer

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "point.3.connected.trianglepath.dotted")
                    .font(.system(size: 48))
                    .foregroundStyle(.tint)
                Text("MiniBridge").font(.largeTitle.bold())
                Text("iPhone 本地 API 桥接服务").foregroundStyle(.secondary)
                HStack {
                    Circle().fill(server.isRunning ? .green : .gray).frame(width: 10, height: 10)
                    Text(server.isRunning ? "服务运行中" : "服务已停止")
                }
                Text("http://127.0.0.1:8765")
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
                Button(server.isRunning ? "停止服务" : "启动服务") {
                    server.isRunning ? server.stop() : server.start()
                }
                .buttonStyle(.borderedProminent)
                Text("第一阶段：本地健康检查端点。上游模型转发与流式传输尚未接入。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .navigationTitle("控制台")
        }
    }
}
