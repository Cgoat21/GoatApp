import SwiftUI

/// Large gradient CTA button
struct GradientCTAButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typography.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.md + 4)
                .background(
                    Theme.Gradients.cta
                )
                .clipShape(Capsule())
                .shadow(
                    color: Theme.Colors.accent.opacity(0.3),
                    radius: 16,
                    x: 0,
                    y: 8
                )
        }
        .buttonStyle(.plain)
    }
}

