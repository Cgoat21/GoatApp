import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public struct WallpaperTheme: Identifiable, Hashable {
    public let id: String
    public let name: String
    public let assetName: String
    public let isPremium: Bool
    public let textColor: Color
    
    public init(id: String, name: String, assetName: String, isPremium: Bool, textColor: Color = .white) {
        self.id = id
        self.name = name
        self.assetName = assetName
        self.isPremium = isPremium
        self.textColor = textColor
    }
}

public enum WallpaperCatalog {
    // Static fallback wallpapers (from app bundle)
    // These are used if Supabase is unavailable or before Supabase data is loaded
    public static let fallback: [WallpaperTheme] = [
        // Free (default)
        WallpaperTheme(id: "flower_sky", name: "Flower Sky", assetName: "wallpaper_flower_sky", isPremium: false, textColor: .white),
        
        // Premium - Nature & scenery
        WallpaperTheme(id: "orange_tiedye", name: "Pink Tie Dye", assetName: "wallpaper_orange_tiedye", isPremium: true, textColor: .white),
        WallpaperTheme(id: "mountain_road", name: "Mountain Road", assetName: "wallpaper_mountain_road", isPremium: true, textColor: .white),
        WallpaperTheme(id: "cherry_blossoms", name: "Cherry Blossoms", assetName: "wallpaper_cherry_blossoms", isPremium: true, textColor: .white),
        WallpaperTheme(id: "autumn_orange", name: "Autumn Forest", assetName: "wallpaper_autumn_orange", isPremium: true, textColor: .white),
        WallpaperTheme(id: "distant_lighthouse", name: "Lighthouse", assetName: "wallpaper_distant_lighthouse", isPremium: true, textColor: .white),
        WallpaperTheme(id: "lone_flower", name: "Lone Flower", assetName: "wallpaper_lone_flower", isPremium: true, textColor: .white),
        WallpaperTheme(id: "mountain_peak", name: "Mountain Peak", assetName: "wallpaper_mountain_peak", isPremium: true, textColor: .white),
        WallpaperTheme(id: "tree_night_sky", name: "Night Sky", assetName: "wallpaper_tree_night_sky", isPremium: true, textColor: .white),
        WallpaperTheme(id: "simple_landscape", name: "Landscape", assetName: "wallpaper_simple_landscape", isPremium: true, textColor: .white),
        
        // Abstract & colors
        WallpaperTheme(id: "dim_lightbulbs", name: "Lightbulbs", assetName: "wallpaper_dim_lightbulbs", isPremium: true, textColor: .white),
        WallpaperTheme(id: "realistic_planets", name: "Planets", assetName: "wallpaper_realistic_planets", isPremium: true, textColor: .white),
        WallpaperTheme(id: "orange_gradient", name: "Sunset Gradient", assetName: "wallpaper_orange_gradient", isPremium: true, textColor: .white),
        WallpaperTheme(id: "purple_flow", name: "Purple Flow", assetName: "wallpaper_purple_flow", isPremium: true, textColor: .white),
        WallpaperTheme(id: "red_lines", name: "Flowing Lines", assetName: "wallpaper_red_lines", isPremium: true, textColor: .white),
    ]
    
    // Legacy compatibility: use fallback as default
    public static var all: [WallpaperTheme] {
        fallback
    }
    
    public static func theme(withID id: String) -> WallpaperTheme? {
        all.first { $0.id == id }
    }
    
    /// Default free wallpaper asset name (Flower Sky)
    public static let defaultFreeAssetName = "wallpaper_flower_sky"
    
    /// Returns the theme for the given asset name, or nil if not found
    public static func theme(forAssetName assetName: String) -> WallpaperTheme? {
        all.first { $0.assetName == assetName }
    }
    
    /// Returns true if the wallpaper is free (non-premium)
    public static func isFreeWallpaper(_ assetName: String) -> Bool {
        theme(forAssetName: assetName)?.isPremium == false
    }
    
    /// Checks if a wallpaper asset is available in the app bundle
    public static func isAssetAvailable(_ assetName: String) -> Bool {
        #if canImport(UIKit)
        return UIImage(named: assetName) != nil
        #elseif canImport(AppKit)
        return NSImage(named: assetName) != nil
        #else
        return false
        #endif
    }
    
    /// Returns only wallpapers that have assets available in the bundle
    public static var available: [WallpaperTheme] {
        all.filter { isAssetAvailable($0.assetName) }
    }
    
    /// Returns wallpapers that are missing assets (for debugging/development)
    public static var missingAssets: [WallpaperTheme] {
        all.filter { !isAssetAvailable($0.assetName) }
    }
    
    // MARK: - Supabase Integration
    
    /// Fetches wallpapers from Supabase and converts them to WallpaperTheme
    /// Falls back to static bundle wallpapers if Supabase is unavailable
    @MainActor
    public static func fetchFromSupabase() async -> [WallpaperTheme] {
        do {
            let rows = try await WallpaperService.shared.fetchWallpaperCatalog()
            
            return rows.map { row in
                // Convert hex color string to Color
                // AppTheme.swift already defines Color(hex:) as non-optional
                let textColor: Color
                if !row.textColor.isEmpty {
                    textColor = Color(hex: row.textColor)
                } else {
                    textColor = .white
                }

                return WallpaperTheme(
                    id: row.id.uuidString,
                    name: row.name,
                    assetName: row.storagePath, // Use storage path as asset name for Supabase wallpapers
                    isPremium: row.isPremium,
                    textColor: textColor
                )
            }
        } catch {
            print("⚠️ WallpaperCatalog: Failed to fetch from Supabase, using fallback: \(error)")
            return fallback
        }
    }
}

// MARK: - Color Extension for Hex Strings
// Note: Color(hex:) is already defined in AppTheme.swift
// This extension is removed to avoid duplicate declaration
