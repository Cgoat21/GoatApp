import SwiftUI

/// Neumorphic card with white background and 3D embossed/raised effect
/// Designed for use on dark green background pages
struct NeumorphicCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(Theme.Spacing.lg)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous)
                    .fill(Theme.whiteButtonBackground)
            )
    }
}
