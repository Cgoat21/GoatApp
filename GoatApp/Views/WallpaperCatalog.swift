import Foundation
import SwiftUI

public struct WallpaperTheme: Identifiable, Hashable {
    public let id: String
    public let name: String
    public let assetName: String
    public let isPremium: Bool
    
    public init(id: String, name: String, assetName: String, isPremium: Bool) {
        self.id = id
        self.name = name
        self.assetName = assetName
        self.isPremium = isPremium
    }
}

public enum WallpaperCatalog {
    public static let all: [WallpaperTheme] = [
        // Free wallpapers
        WallpaperTheme(id: "default", name: "Default", assetName: "wallpaper_default", isPremium: false),
        WallpaperTheme(id: "sunset", name: "Sunset", assetName: "wallpaper_sunset", isPremium: false),
        WallpaperTheme(id: "ocean", name: "Ocean", assetName: "wallpaper_ocean", isPremium: false),
        WallpaperTheme(id: "forest", name: "Forest", assetName: "wallpaper_forest", isPremium: false),
        WallpaperTheme(id: "gradient_blue", name: "Calm Blue", assetName: "wallpaper_gradient_blue", isPremium: false),
        WallpaperTheme(id: "gradient_purple", name: "Purple Dream", assetName: "wallpaper_gradient_purple", isPremium: false),
        WallpaperTheme(id: "gradient_green", name: "Nature Green", assetName: "wallpaper_gradient_green", isPremium: false),
        WallpaperTheme(id: "abstract_1", name: "Abstract Waves", assetName: "wallpaper_abstract_1", isPremium: false),
        WallpaperTheme(id: "dark_mode", name: "Dark Mode", assetName: "wallpaper_dark_mode", isPremium: false),
        
        // Premium wallpapers
        WallpaperTheme(id: "aurora", name: "Aurora", assetName: "wallpaper_aurora", isPremium: true),
        WallpaperTheme(id: "mountain", name: "Mountain Peak", assetName: "wallpaper_mountain", isPremium: true),
        WallpaperTheme(id: "space", name: "Deep Space", assetName: "wallpaper_space", isPremium: true),
        WallpaperTheme(id: "abstract_premium", name: "Abstract Premium", assetName: "wallpaper_abstract_premium", isPremium: true),
    ]
    
    public static func theme(withID id: String) -> WallpaperTheme? {
        all.first { $0.id == id }
    }
}

