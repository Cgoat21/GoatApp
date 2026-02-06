import SwiftUI

/// Centralized theme system for the "mint cloud" design
enum AppTheme {
    // MARK: - Colors
    
    struct ThemeColors {
        // Backgrounds
        static var bg: Color {
            Color(light: Color(hex: "#F0F8F6"), dark: Color(hex: "#1A2B2A"))
        }
        
        static var bg2: Color {
            Color(light: Color(hex: "#E8F4F1"), dark: Color(hex: "#152422"))
        }
        
        // Surfaces (glass cards)
        static var surface: Color {
            Color(light: Color.white.opacity(0.85), dark: Color(hex: "#1F3A38").opacity(0.9))
        }
        
        static var surface2: Color {
            Color(light: Color(hex: "#F5FBF9"), dark: Color(hex: "#234240"))
        }
        
        // Borders & Strokes
        static var stroke: Color {
            Color(light: Color(hex: "#3B4948").opacity(0.15), dark: Color(hex: "#5A7A78").opacity(0.3))
        }
        
        // Shadows
        static var shadow: Color {
            Color(light: Color(hex: "#3B4948").opacity(0.08), dark: Color.black.opacity(0.3))
        }
        
        // Text
        static var textPrimary: Color {
            Color(light: Color(hex: "#3B4948"), dark: Color(hex: "#E8F4F1"))
        }
        
        static var textSecondary: Color {
            Color(light: Color(hex: "#3B4948").opacity(0.65), dark: Color(hex: "#B8D4D0"))
        }
        
        static var textTertiary: Color {
            Color(light: Color(hex: "#3B4948").opacity(0.45), dark: Color(hex: "#8FA8A5"))
        }
        
        // Accents
        static var accent: Color {
            Color(light: Color(hex: "#4ECDC4"), dark: Color(hex: "#5EDDD4"))
        }
        
        static var accent2: Color {
            Color(hex: "#EC8C6F") // Coral highlight
        }
        
        // Icon backgrounds
        static var iconBg: Color {
            Color(light: Color(hex: "#E0F2EF"), dark: Color(hex: "#2A4A48"))
        }
    }
    
    // MARK: - Typography
    
    struct ThemeTypography {
        static let titleLarge = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title = Font.system(size: 24, weight: .bold, design: .rounded)
        static let section = Font.system(size: 20, weight: .bold, design: .rounded)
        static let body = Font.system(size: 16, weight: .regular, design: .rounded)
        static let caption = Font.system(size: 14, weight: .regular, design: .rounded)
        static let captionSmall = Font.system(size: 13, weight: .regular, design: .rounded)
    }
    
    // MARK: - Layout
    
    struct ThemeLayout {
        static let pad: CGFloat = 16
        static let gap: CGFloat = 12
        static let radiusCard: CGFloat = 22
        static let radiusPill: CGFloat = 18
        static let radiusTile: CGFloat = 20
        static let shadowRadius: CGFloat = 8
        static let shadowOffset = CGSize(width: 0, height: 2)
    }
    
    // MARK: - Convenience Access
    
    static var colors: ThemeColors.Type { ThemeColors.self }
    static var type: ThemeTypography.Type { ThemeTypography.self }
    static var layout: ThemeLayout.Type { ThemeLayout.self }
    
    // MARK: - Backward Compatibility (convenience properties)
    
    // Backgrounds
    static var bg: Color { colors.bg }
    static var bg2: Color { colors.bg2 }
    static var surface: Color { colors.surface }
    static var surface2: Color { colors.surface2 }
    
    // Text
    static var textPrimary: Color { colors.textPrimary }
    static var textSecondary: Color { colors.textSecondary }
    static var textTertiary: Color { colors.textTertiary }
    
    // Accents
    static var accent: Color { colors.accent }
    static var accent2: Color { colors.accent2 }
    
    // Legacy properties (for compatibility)
    static var primary: Color { colors.textPrimary }
    static var cardBackground: Color { colors.surface }
    static var cardBackground2: Color { colors.surface2 }
    static var divider: Color { colors.stroke }
    static var shadowColor: Color { colors.shadow }
    static var shadowRadius: CGFloat { layout.shadowRadius }
    static var shadowOffset: CGSize { layout.shadowOffset }
    static var cornerRadius: CGFloat { layout.radiusCard }
    static var cornerRadiusLarge: CGFloat { layout.radiusCard }
    static var cornerRadiusSmall: CGFloat { layout.radiusPill }
}

// MARK: - Color Extension for Dynamic Colors

extension Color {
    /// Creates a dynamic color that adapts to light/dark mode
    init(light: Color, dark: Color) {
        #if os(iOS)
        self.init(UIColor { traitCollection in
            switch traitCollection.userInterfaceStyle {
            case .dark:
                return UIColor(dark)
            default:
                return UIColor(light)
            }
        })
        #else
        self = light
        #endif
    }
    
    /// Creates a color from hex string
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Modifiers

extension View {
    /// Applies the themed background
    func themedBackground() -> some View {
        self.background(
            LinearGradient(
                colors: [
                    AppTheme.colors.bg,
                    AppTheme.colors.bg2
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        )
    }
    
    /// Applies glass card styling
    func themedCard(padding: CGFloat = 14) -> some View {
        self
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.layout.radiusCard, style: .continuous)
                    .fill(AppTheme.colors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.layout.radiusCard, style: .continuous)
                            .stroke(AppTheme.colors.stroke, lineWidth: 1)
                    )
            )
            .shadow(
                color: AppTheme.colors.shadow,
                radius: AppTheme.layout.shadowRadius,
                x: AppTheme.layout.shadowOffset.width,
                y: AppTheme.layout.shadowOffset.height
            )
    }
}
