import SwiftUI

/// Extension for applying neumorphic styling to views
extension View {
    /// Applies neumorphic embossed and raised shadow effects
    func neumorphicStyle() -> some View {
        self
            .shadow(
                color: Theme.Neumorphic.embossed.color,
                radius: Theme.Neumorphic.embossed.radius,
                x: Theme.Neumorphic.embossed.offset.width,
                y: Theme.Neumorphic.embossed.offset.height
            )
            .shadow(
                color: Theme.Neumorphic.raised.color,
                radius: Theme.Neumorphic.raised.radius,
                x: Theme.Neumorphic.raised.offset.width,
                y: Theme.Neumorphic.raised.offset.height
            )
    }
}
