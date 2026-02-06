import SwiftUI

struct PremiumView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 56))
                    .foregroundColor(.yellow)
                    .padding(.top, 40)
                
                Text("Upgrade to Premium")
                    .font(.title)
                    .bold()
                
                Text("• More wallpapers")
                    .font(.body)
                
                Text("• Unlimited categories")
                    .font(.body)
                
                Text("• Remove ads")
                    .font(.body)
                
                Button("Start Premium") {
                    router.showPremiumSheet = true
                }
                .buttonStyle(.borderedProminent)
                
                Button("Not now") {
                    router.pop()
                }
                .buttonStyle(.bordered)
                
                Spacer(minLength: 32)
            }
            .padding(16)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
