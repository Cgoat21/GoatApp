import SwiftUI

/// Primary CTA button
struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    
    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }
    
    init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            print("PRIMARY BUTTON TAP: \(title) ✅")
            action()
        }) {
            Text(title)
                .font(Theme.Typography.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Theme.Colors.mint, Theme.Colors.softTeal],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(
                    color: Theme.Colors.accent.opacity(0.3),
                    radius: 12,
                    x: 0,
                    y: 6
                )
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous))
    }
}

