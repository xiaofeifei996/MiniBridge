import Foundation
import Network
import Combine

@MainActor
final class LocalAPIServer: ObservableObject {
    @Published private(set) var isRunning = false
    private var listener: NWListener?

    func start() {
        guard listener == nil else { return }
        do {
            let parameters = NWParameters.tcp
            parameters.requiredLocalEndpoint = .hostPort(
                host: NWEndpoint.Host("127.0.0.1"),
                port: NWEndpoint.Port(rawValue: 8765)!
            )
            let newListener = try NWListener(using: parameters)
            newListener.newConnectionHandler = { connection in
                connection.start(queue: .global(qos: .userInitiated))
                Self.receive(on: connection)
            }
            newListener.stateUpdateHandler = { [weak self] state in
                Task { @MainActor in
                    switch state {
                    case .ready: self?.isRunning = true
                    case .failed, .cancelled:
                        self?.isRunning = false
                        self?.listener = nil
                    default: break
                    }
                }
            }
            listener = newListener
            newListener.start(queue: .global(qos: .userInitiated))
        } catch {
            isRunning = false
        }
    }

    func stop() {
        listener?.cancel()
        listener = nil
        isRunning = false
    }

    nonisolated private static func receive(on connection: NWConnection) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 16_384) { data, _, _, _ in
            guard let data, let request = String(data: data, encoding: .utf8) else {
                connection.cancel()
                return
            }
            let path = request.components(separatedBy: " ").dropFirst().first ?? "/"
            let body = path == "/health"
                ? #"{"status":"ok","service":"MiniBridge"}"#
                : #"{"error":"not_found","message":"Use GET /health"}"#
            let status = path == "/health" ? "200 OK" : "404 Not Found"
            let response = "HTTP/1.1 \(status)\r\nContent-Type: application/json\r\nContent-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n\(body)"
            connection.send(content: response.data(using: .utf8), completion: .contentProcessed { _ in
                connection.cancel()
            })
        }
    }
}
