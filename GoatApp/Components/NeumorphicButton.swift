import SwiftUI

/// Neumorphic button with white background and dark gray text
/// Designed for use on dark green background pages
struct NeumorphicButton: View {
    let title: String
    let action: () -> Void
    let icon: String? // Optional icon
    
    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    init(title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.darkGreenIcon)
                }
                Text(title)
                    .font(Theme.Typography.headline)
                    .foregroundColor(Theme.buttonTextDark)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous)
                    .fill(Theme.whiteButtonBackground)
            )
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous))
    }
}
