import SwiftUI

/// Centralized theme colors for light and dark mode
enum Theme {
    // MARK: - Card Colors
    static var cardBackground: Color {
        Color.white.opacity(0.65) // Light mode
    }
    
    static var cardBackgroundDark: Color {
        Color.black.opacity(0.3) // Dark mode
    }
    
    // MARK: - Text Colors
    static var textPrimary: Color {
        .primary
    }
    
    static var textSecondary: Color {
        .secondary
    }
    
    static var textTertiary: Color {
        Color.secondary.opacity(0.7)
    }
    
    // MARK: - Accent Colors
    static var accent: Color {
        Color.mint
    }
    
    static var accentDark: Color {
        Color.teal
    }
    
    // MARK: - Shadow
    static var shadowColor: Color {
        Color.black.opacity(0.08)
    }
    
    static var shadowRadius: CGFloat {
        12
    }
    
    static var shadowOffset: CGSize {
        CGSize(width: 0, height: 6)
    }
    
    // MARK: - Corner Radius
    static var cardCornerRadius: CGFloat {
        24
    }
    
    static var smallCornerRadius: CGFloat {
        16
    }
    
    static var largeCornerRadius: CGFloat {
        28
    }
    
    // MARK: - Card Background (Adaptive)
    static func cardFill() -> Color {
        #if os(iOS)
        if UITraitCollection.current.userInterfaceStyle == .dark {
            return cardBackgroundDark
        } else {
            return cardBackground
        }
        #else
        return cardBackground
        #endif
    }
    
    // MARK: - Gradients
    struct Gradients {
        static var background: LinearGradient {
            LinearGradient(
                colors: [
                    Color.white,
                    Color(.systemMint).opacity(0.12)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        
        static var cta: LinearGradient {
            LinearGradient(
                colors: [
                    accent,
                    accentDark
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
    
    // MARK: - Nested structs for backward compatibility
    struct Colors {
        static var textPrimary: Color { Theme.textPrimary }
        static var textSecondary: Color { Theme.textSecondary }
        static var textTertiary: Color { Theme.textTertiary }
        static var accent: Color { Theme.accent }
        static var surface: Color { Theme.cardBackground }
        static var border: Color { Color.secondary.opacity(0.2) }
        static var mint: Color { Color.mint }
        static var softTeal: Color { Color.teal }
    }
    
    struct Spacing {
        static var sm: CGFloat { 8 }
        static var md: CGFloat { 16 }
        static var lg: CGFloat { 24 }
    }
    
    struct Typography {
        static var headline: Font { Font.system(size: 18, weight: .semibold) }
        static var body: Font { Font.system(size: 16, weight: .regular) }
        static var title2: Font { Font.system(size: 22, weight: .bold) }
        static var caption: Font { Font.system(size: 14, weight: .regular) }
    }
    
    struct Radius {
        static var small: CGFloat { Theme.smallCornerRadius }
        static var medium: CGFloat { Theme.cardCornerRadius }
        static var large: CGFloat { Theme.largeCornerRadius }
    }
    
    struct Shadow {
        struct ShadowStyle {
            let color: Color
            let radius: CGFloat
            let offset: CGSize
        }
        
        static var soft: ShadowStyle {
            ShadowStyle(
                color: Theme.shadowColor,
                radius: Theme.shadowRadius,
                offset: Theme.shadowOffset
            )
        }
    }
    
    // MARK: - Dark Green Background Colors
    static var darkGreenHeading: Color {
        Color.white
    }
    
    static var darkGreenBody: Color {
        Color(red: 0.85, green: 0.85, blue: 0.85) // Light gray
    }
    
    static var darkGreenIcon: Color {
        Color(red: 0.4, green: 0.85, blue: 0.6) // Light green
    }

    /// Forest green used for collection-related UI (home feed bookmark, Save to Collection sheet, explore tiles).
    static var forestGreen: Color {
        Color(red: 0.15, green: 0.35, blue: 0.28)
    }
    
    static var whiteButtonBackground: Color {
        Color.white
    }
    
    static var buttonTextDark: Color {
        Color(red: 0.18, green: 0.28, blue: 0.25) // Dark green-gray matching theme - readable on white
    }
    
    // MARK: - Neumorphic Shadows
    struct Neumorphic {
        static var embossed: Shadow.ShadowStyle {
            Shadow.ShadowStyle(
                color: Color.black.opacity(0.25),
                radius: 8,
                offset: CGSize(width: 2, height: 2)
            )
        }
        
        static var raised: Shadow.ShadowStyle {
            Shadow.ShadowStyle(
                color: Color.white.opacity(0.7),
                radius: 8,
                offset: CGSize(width: -2, height: -2)
            )
        }
        
        static var combined: (embossed: Shadow.ShadowStyle, raised: Shadow.ShadowStyle) {
            (embossed: embossed, raised: raised)
        }
    }
}

