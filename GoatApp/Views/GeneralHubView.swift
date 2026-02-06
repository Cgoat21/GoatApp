import SwiftUI

struct GeneralHubView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Explore Topics")
                    .font(.largeTitle)
                    .bold()
                    .padding(.top, 8)
                
                Text("Browse topics and categories")
                    .font(.body)
                    .foregroundColor(.secondary)
                
                Button("Liked Facts") {
                    print("Liked Facts tapped")
                    router.push(.likedFacts)
                }
                .buttonStyle(.bordered)
                
                Button("Themes") {
                    print("Themes tapped")
                    router.push(.themes)
                }
                .buttonStyle(.bordered)
            }
            .padding(16)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
