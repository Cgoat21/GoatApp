import SwiftUI

/// Themed background view with mint cloud gradient
struct ThemedBackground: View {
    var body: some View {
        ZStack {
            // Primary gradient
            LinearGradient(
                colors: [
                    AppTheme.colors.bg,
                    AppTheme.colors.bg2
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Optional subtle noise/texture overlay (can be added later)
            // For now, just the gradient
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

