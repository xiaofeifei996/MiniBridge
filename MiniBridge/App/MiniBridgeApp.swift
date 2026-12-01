import SwiftUI

@main
struct MiniBridgeApp: App {
    @StateObject private var server = LocalAPIServer()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(server)
        }
    }
}
