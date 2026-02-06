import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ThemesView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    
    // Theme sections - 3 sections, multiple themes each, same names as WallpaperCatalog
    
    // Section 1: For You – Free wallpaper only (1 theme)
    private var forYouThemes: [WallpaperTheme] {
        let ids = ["flower_sky"]
        return WallpaperCatalog.all.filter { ids.contains($0.id) }
    }
    
    // Section 2: Nature (7 themes)
    private var natureThemes: [WallpaperTheme] {
        let ids = ["cherry_blossoms", "autumn_orange", "lone_flower", "mountain_peak", "distant_lighthouse", "tree_night_sky", "simple_landscape", "mountain_road", "orange_tiedye"]
        return WallpaperCatalog.all.filter { ids.contains($0.id) }
    }
    
    // Section 3: Abstract & Colors (5 themes)
    private var abstractThemes: [WallpaperTheme] {
        let ids = ["dim_lightbulbs", "realistic_planets", "orange_gradient", "purple_flow", "red_lines"]
        return WallpaperCatalog.all.filter { ids.contains($0.id) }
    }

    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Theme Shop")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                        
                        Text("Choose your perfect wallpaper")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.darkGreenBody)
                    }
                    .padding(.top, 12)
                    
                    // For You Section
                    if !forYouThemes.isEmpty {
                        themeSection(
                            title: "For You",
                            subtitle: "Free themes to get started",
                            themes: forYouThemes
                        )
                    }

                    // Nature Section
                    if !natureThemes.isEmpty {
                        themeSection(
                            title: "Nature",
                            subtitle: "Scenery, flowers & outdoors",
                            themes: natureThemes
                        )
                    }
                    
                    // Abstract & Colors Section
                    if !abstractThemes.isEmpty {
                        themeSection(
                            title: "Abstract & Colors",
                            subtitle: "Beautiful patterns and gradients",
                            themes: abstractThemes
                        )
                    }
                    
                    // Debug: Show missing assets info (only in DEBUG mode)
                            #if DEBUG
                            if !WallpaperCatalog.missingAssets.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Missing Assets (DEBUG)")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.orange)
                                    
                                    ForEach(WallpaperCatalog.missingAssets, id: \.id) { theme in
                                        Text("• \(theme.name) - \(theme.assetName)")
                                            .font(.system(size: 11))
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.orange.opacity(0.1))
                        )
                    }
                            #endif
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    @ViewBuilder
    private func themeSection(title: String, subtitle: String, themes: [WallpaperTheme]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section header
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Theme.darkGreenHeading)
                
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.darkGreenBody)
            }
            
            // Horizontal scrolling themes
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                ForEach(themes) { theme in
                    ThemeShopCard(
                        theme: theme,
                        isSelected: appState.selectedWallpaper == theme.assetName,
                        isPremium: appState.isPremium,
                        onTap: {
                            handleThemeSelection(theme)
                        }
                    )
                        .frame(width: 160)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
    
    private func handleThemeSelection(_ theme: WallpaperTheme) {
        // Check if theme is premium and user is not premium
        if theme.isPremium && !appState.isPremium {
            // Show paywall sheet instead of navigating
            router.showPremiumSheet = true
            return
        }
        
        // Apply theme - use assetName directly
        print("🎨 Setting wallpaper to: \(theme.assetName)")
                        appState.setWallpaper(theme.assetName)
        
        // Verify the wallpaper was set
        print("✅ Current wallpaper: \(appState.selectedWallpaper)")
        
        if appState.hapticsEnabled {
            #if canImport(UIKit)
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            #endif
        }
    }
    
    private func wallpaperImageAvailable(name: String) -> Bool {
        #if canImport(UIKit)
        let image = UIImage(named: name)
        if image == nil {
            print("⚠️ ThemesView: Wallpaper image not found: '\(name)'")
        } else {
            print("✅ ThemesView: Wallpaper image found: '\(name)'")
        }
        return image != nil
        #elseif canImport(AppKit)
        return NSImage(named: name) != nil
        #else
        return false
        #endif
    }
}

// MARK: - Theme Shop Card

private struct ThemeShopCard: View {
    let theme: WallpaperTheme
    let isSelected: Bool
    let isPremium: Bool
    let onTap: () -> Void
    
    private var isLocked: Bool {
        theme.isPremium && !isPremium
    }
    
    var body: some View {
        Button(action: {
            onTap()
        }) {
            VStack(spacing: 0) {
                // Wallpaper preview
                        ZStack(alignment: .topTrailing) {
                    // Try to load the image - use assetName directly
                    let assetName = theme.assetName
                    let hasImage = wallpaperImageAvailable(name: assetName)
                    
                    if hasImage {
                        Image(assetName)
                                        .resizable()
                                        .scaledToFill()
                            .frame(width: 160, height: 200)
                            .clipped()
                            .contentShape(Rectangle())
                                } else {
                        // Fallback placeholder - show a visible gradient placeholder with asset name
                            ZStack {
                                LinearGradient(
                                    colors: [
                                    Color(red: 0.2, green: 0.3, blue: 0.4),
                                    Color(red: 0.1, green: 0.2, blue: 0.3)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            VStack(spacing: 8) {
                                Image(systemName: "photo.fill")
                                    .font(.system(size: 40, weight: .light))
                                    .foregroundColor(.white.opacity(0.6))
                                
                                Text("Missing Image")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.8))
                                
                                Text(assetName)
                                    .font(.system(size: 10, weight: .regular))
                                    .foregroundColor(.white.opacity(0.5))
                                    .lineLimit(1)
                                    .padding(.horizontal, 8)
                        }
                    }
                        .frame(width: 160, height: 200)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.orange.opacity(0.5), lineWidth: 2)
                        )
                    }
                    
                    // Lock overlay for premium themes (when user doesn't have premium) - single crown indicator
                    if isLocked {
                        ZStack {
                            // Dark overlay
                            Color.black.opacity(0.5)
                            
                            // Gold crown icon with Premium text
                            VStack(spacing: 8) {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 32, weight: .semibold))
                                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                                    .shadow(color: Color.black.opacity(0.5), radius: 4, x: 0, y: 2)
                                
                                Text("Premium")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .zIndex(5) // Below crown icon but above wallpaper
                    }
                    
                    // Selected indicator
                    if isSelected && !isLocked {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                                    .background(
                                        Circle()
                                            .fill(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                                            .padding(2)
                                    )
                                    .padding(8)
                            }
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                
                // Card info section
                VStack(spacing: 6) {
                    Text(theme.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    if isLocked {
                        Text("Unlock with Premium")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.orange)
                    } else if isSelected {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 10))
                            Text("Active")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                    } else {
                        Text("Tap to apply")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .padding(.horizontal, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.9))
                )
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.9))
                    .shadow(
                        color: isSelected ? Color(red: 1.0, green: 0.84, blue: 0.0).opacity(0.3) : Color.black.opacity(0.1),
                        radius: isSelected ? 12 : 8,
                        x: 0,
                        y: isSelected ? 6 : 4
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        isSelected ? Color(red: 1.0, green: 0.84, blue: 0.0) : Color.clear,
                        lineWidth: isSelected ? 2 : 0
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    private func wallpaperImageAvailable(name: String) -> Bool {
        #if canImport(UIKit)
        // Try loading the image
        guard let image = UIImage(named: name) else {
            print("⚠️ ThemeShopCard: Wallpaper image not found: '\(name)'")
            print("   → Make sure '\(name)' is added to Assets.xcassets as an Image Set")
            return false
        }
        print("✅ ThemeShopCard: Wallpaper image found: '\(name)' (size: \(image.size.width)x\(image.size.height))")
        return true
        #elseif canImport(AppKit)
        return NSImage(named: name) != nil
        #else
        return false
        #endif
    }
}

#Preview {
    NavigationStack {
        ThemesView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}
