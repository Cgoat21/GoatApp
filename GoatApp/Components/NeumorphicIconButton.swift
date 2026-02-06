import SwiftUI

/// Neumorphic icon-only button with light green icon
/// Designed for use on dark green background pages
struct NeumorphicIconButton: View {
    let systemName: String
    let action: () -> Void
    let size: CGFloat
    
    init(systemName: String, size: CGFloat = 44, action: @escaping () -> Void) {
        self.systemName = systemName
        self.size = size
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundColor(Theme.darkGreenIcon)
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(Theme.whiteButtonBackground)
                )
        }
        .buttonStyle(.plain)
        .contentShape(Circle())
    }
}
