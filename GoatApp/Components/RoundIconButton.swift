import SwiftUI

/// Round icon button for navigation
struct RoundIconButton: View {
    let systemName: String
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            print("ROUND ICON BUTTON TAP ✅")
            action()
        }) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Theme.Colors.textPrimary)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Theme.Colors.surface)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.35), lineWidth: 1)
                        )
                )
                .shadow(
                    color: Color.black.opacity(0.08),
                    radius: 4,
                    x: 0,
                    y: 2
                )
        }
        .buttonStyle(.plain)
        .contentShape(Circle())
    }
}

