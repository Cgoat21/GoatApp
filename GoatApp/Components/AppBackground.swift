import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Global app background component for all destination pages
/// Uses solid light mint green background that matches the app theme
struct AppBackground: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        GeometryReader { geo in
            // Solid professional dark green with very subtle gradient
            LinearGradient(
                colors: [
                    Color(red: 0.15, green: 0.35, blue: 0.28), // Dark forest green
                    Color(red: 0.12, green: 0.30, blue: 0.24)  // Slightly darker green
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

