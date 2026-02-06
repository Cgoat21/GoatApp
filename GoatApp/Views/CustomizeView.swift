import SwiftUI

struct CustomizeView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                Text("Customize")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(Theme.darkGreenHeading)
                    .padding(.top, 8)
                
                Text("Personalize your app experience")
                    .font(.body)
                    .foregroundColor(Theme.darkGreenBody)
                
                NeumorphicButton("Wallpaper", icon: "photo.fill") {
                    print("Wallpaper tapped")
                    router.push(.themes)
                }
                
                NeumorphicButton("App Icon", icon: "app.badge.fill") {
                    print("App Icon tapped")
                    router.push(.appIcon)
                }
                
                Toggle("Show Source Labels", isOn: $appState.showSourceLabels)
                
                Toggle("Haptics", isOn: $appState.hapticsEnabled)
                }
                .padding(16)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
