import SwiftUI

/// Light mint green background view
struct CloudBackgroundView: View {
    let variant: Variant
    
    enum Variant {
        case light
        case soft
        case dark
    }
    
    var body: some View {
        // Solid professional dark green with very subtle gradient
        LinearGradient(
            colors: [
                Color(red: 0.15, green: 0.35, blue: 0.28), // Dark forest green
                Color(red: 0.12, green: 0.30, blue: 0.24)  // Slightly darker green
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

