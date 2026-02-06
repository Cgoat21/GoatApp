import SwiftUI

struct ProfileViewNew: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Profile")
                    .font(.largeTitle)
                    .bold()
                    .padding(.top, 8)
                
                Text("Manage your account and preferences")
                    .font(.body)
                    .foregroundColor(.secondary)
                
                Text("Streak: \(appState.streakCount) days")
                    .font(.headline)
                
                Button("Unlock Premium") {
                    print("Premium tapped")
                    router.push(.premium)
                }
                .buttonStyle(.borderedProminent)
                
                Button("App Icon") {
                    print("App Icon tapped")
                    router.push(.appIcon)
                }
                .buttonStyle(.bordered)
                
                Button("Liked Facts") {
                    print("Liked Facts tapped")
                    router.push(.likedFacts)
                }
                .buttonStyle(.bordered)
                
                Button("My Facts") {
                    print("My Facts tapped")
                    router.push(.myFacts)
                }
                .buttonStyle(.bordered)
                
                Button("Collections") {
                    print("Collections tapped")
                    router.push(.collections)
                }
                .buttonStyle(.bordered)
            }
            .padding(16)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
