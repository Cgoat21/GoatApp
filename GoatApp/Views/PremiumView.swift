import SwiftUI

struct PremiumView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "crown.fill")
                .font(.system(size: 56))
                .foregroundStyle(.yellow)
            Text("Upgrade to Premium")
                .font(.largeTitle.bold())
            VStack(alignment: .leading, spacing: 8) {
                Label("More wallpapers", systemImage: "photo.on.rectangle")
                Label("Unlimited categories", systemImage: "infinity")
                Label("Remove ads", systemImage: "nosign")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            Button {
                appState.isPremium = true
            } label: {
                Text("Start Premium")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(.blue, in: Capsule())
                    .foregroundStyle(.white)
            }
            Button("Not now") {}
                .padding(.top, 4)
            Spacer()
        }
        .padding()
        .navigationTitle("Premium")
    }
}
