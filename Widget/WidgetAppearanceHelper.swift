//
//  WidgetAppearanceHelper.swift
//  Widget
//
//  Maps stored appearance strings to SwiftUI types for widget rendering
//

import SwiftUI
import WidgetKit

enum WidgetAppearanceHelper {
    
    static func accentColor(for name: String) -> Color {
        switch name {
        case "mint": return .mint
        case "blue": return .blue
        case "purple": return .purple
        case "orange": return .orange
        default: return Color(.secondaryLabel)
        }
    }
    
    static func fontWeight(for weight: String) -> Font.Weight {
        switch weight {
        case "medium": return .medium
        case "semibold": return .semibold
        default: return .regular
        }
    }
}

extension View {
    /// Applies the widget container background based on stored style string
    @ViewBuilder
    func widgetContainerBackground(style: String) -> some View {
        switch style {
        case "quaternary":
            self.containerBackground(.fill.quaternary, for: .widget)
        case "secondary":
            self.containerBackground(.fill.secondary, for: .widget)
        case "mint":
            self.containerBackground(for: .widget) { Color.mint.opacity(0.35) }
        case "indigo":
            self.containerBackground(for: .widget) { Color.indigo.opacity(0.3) }
        case "teal":
            self.containerBackground(for: .widget) { Color.teal.opacity(0.3) }
        default:
            self.containerBackground(.fill.tertiary, for: .widget)
        }
    }
}
