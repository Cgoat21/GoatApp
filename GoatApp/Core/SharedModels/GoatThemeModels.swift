//
//  GoatThemeModels.swift
//  Shared Models
//
//  Theme models
//

import Foundation
import SwiftUI

// MARK: - Theme ID

public enum GoatThemeID: String, CaseIterable, Codable, Identifiable, Hashable {
    case mintSky = "mintSky"
    case midnightMint = "midnightMint"
    case cloudCream = "cloudCream"
    case oceanNight = "oceanNight"
    case sunsetCoral = "sunsetCoral"
    case forestGreen = "forestGreen"
    case lavenderDream = "lavenderDream"
    case charcoalDark = "charcoalDark"
    
    public var id: String { rawValue }
    
    public var displayName: String {
        switch self {
        case .mintSky: return "Mint Sky"
        case .midnightMint: return "Midnight Mint"
        case .cloudCream: return "Cloud Cream"
        case .oceanNight: return "Ocean Night"
        case .sunsetCoral: return "Sunset Coral"
        case .forestGreen: return "Forest Green"
        case .lavenderDream: return "Lavender Dream"
        case .charcoalDark: return "Charcoal Dark"
        }
    }
}

// MARK: - Theme Model

public struct GoatTheme: Codable, Hashable {
    public let id: GoatThemeID
    public let displayName: String
    public let primaryHex: String
    public let secondaryHex: String
    public let cardFillHex: String
    public let textHex: String
    
    public init(
        id: GoatThemeID,
        displayName: String,
        primaryHex: String,
        secondaryHex: String,
        cardFillHex: String,
        textHex: String
    ) {
        self.id = id
        self.displayName = displayName
        self.primaryHex = primaryHex
        self.secondaryHex = secondaryHex
        self.cardFillHex = cardFillHex
        self.textHex = textHex
    }
}

// MARK: - Theme Catalog

public enum GoatThemes {
    public static let catalog: [GoatThemeID: GoatTheme] = [
        .mintSky: GoatTheme(
            id: .mintSky,
            displayName: "Mint Sky",
            primaryHex: "#4ECDC4",
            secondaryHex: "#5EDDD4",
            cardFillHex: "#F0F8F6",
            textHex: "#3B4948"
        ),
        .midnightMint: GoatTheme(
            id: .midnightMint,
            displayName: "Midnight Mint",
            primaryHex: "#5EDDD4",
            secondaryHex: "#4ECDC4",
            cardFillHex: "#1A2B2A",
            textHex: "#E8F4F1"
        ),
        .cloudCream: GoatTheme(
            id: .cloudCream,
            displayName: "Cloud Cream",
            primaryHex: "#EC8C6F",
            secondaryHex: "#F5A88A",
            cardFillHex: "#FFF8F0",
            textHex: "#4A3B2A"
        ),
        .oceanNight: GoatTheme(
            id: .oceanNight,
            displayName: "Ocean Night",
            primaryHex: "#4A90E2",
            secondaryHex: "#5BA3F5",
            cardFillHex: "#1A2B3A",
            textHex: "#E8F4F8"
        ),
        .sunsetCoral: GoatTheme(
            id: .sunsetCoral,
            displayName: "Sunset Coral",
            primaryHex: "#EC8C6F",
            secondaryHex: "#F5A88A",
            cardFillHex: "#FFF5F0",
            textHex: "#4A2B1A"
        ),
        .forestGreen: GoatTheme(
            id: .forestGreen,
            displayName: "Forest Green",
            primaryHex: "#5CB85C",
            secondaryHex: "#6DC86D",
            cardFillHex: "#F0F8F0",
            textHex: "#2A3B2A"
        ),
        .lavenderDream: GoatTheme(
            id: .lavenderDream,
            displayName: "Lavender Dream",
            primaryHex: "#9B7EDE",
            secondaryHex: "#AC8FEF",
            cardFillHex: "#F8F0FF",
            textHex: "#3B2A4A"
        ),
        .charcoalDark: GoatTheme(
            id: .charcoalDark,
            displayName: "Charcoal Dark",
            primaryHex: "#6C7A7A",
            secondaryHex: "#7D8B8B",
            cardFillHex: "#1A1A1A",
            textHex: "#E8E8E8"
        )
    ]
    
    public static func theme(for id: GoatThemeID) -> GoatTheme {
        catalog[id] ?? catalog[.mintSky]!
    }
}

// MARK: - Color Extensions
// Note: Color(hex:) is already defined in AppTheme.swift for the app target
// This file is shared with the widget extension, which has its own Color extension


