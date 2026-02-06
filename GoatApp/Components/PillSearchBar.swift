import SwiftUI

/// Pill-shaped search bar that's tappable
struct PillSearchBar: View {
    let placeholder: String
    let tapAction: () -> Void
    
    var body: some View {
        Button(action: {
            print("PILL SEARCH BAR TAP ✅")
            tapAction()
        }) {
            HStack(spacing: Theme.Spacing.sm) {
                Image("ic_search")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text(placeholder)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm + 2)
            .background(
                Capsule()
                    .fill(Theme.Colors.surface)
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.35), lineWidth: 1)
                    )
            )
            .shadow(
                color: Color.black.opacity(0.06),
                radius: 8,
                x: 0,
                y: 2
            )
        }
        .buttonStyle(.plain)
        .contentShape(Capsule())
    }
}

