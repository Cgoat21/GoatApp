import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()

    var body: some View {
        HomeFeedView()
            .environmentObject(appState)
    }
}

#Preview {
    ContentView()
}

