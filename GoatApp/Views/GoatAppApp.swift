import SwiftUI

@main
struct GoatAppApp: App {
    @StateObject var appState = AppState()
    @StateObject var router = Router()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(router)
        }
    }
}
