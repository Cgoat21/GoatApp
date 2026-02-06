import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Theme Package Model

struct ThemePackage: Identifiable, Hashable {
    let id: String
    let name: String
    let wallpaperTheme: WallpaperTheme
    let isPremium: Bool
    let category: ThemeCategory
    
    enum ThemeCategory: String, CaseIterable {
        case forYou = "For You"
        case nature = "Nature"
        case abstract = "Abstract"
    }
}

// MARK: - Theme Catalog (3 sections, uses WallpaperCatalog names for consistency)

enum ThemePackageCatalog {
    /// Section 1: For You – Free wallpaper only (1 theme)
    static let forYou: [ThemePackage] = {
        let ids = ["flower_sky"]
        return WallpaperCatalog.all
            .filter { ids.contains($0.id) }
            .map { theme(theme: $0, category: .forYou) }
    }()
    
    /// Section 2: Nature – Scenery, flowers, outdoors (7 themes)
    static let nature: [ThemePackage] = {
        let ids = ["cherry_blossoms", "autumn_orange", "lone_flower", "mountain_peak", "distant_lighthouse", "tree_night_sky", "simple_landscape", "mountain_road", "orange_tiedye"]
        return WallpaperCatalog.all
            .filter { ids.contains($0.id) }
            .map { theme(theme: $0, category: .nature) }
    }()
    
    /// Section 3: Abstract & Colors – Patterns and gradients (5 themes)
    static let abstract: [ThemePackage] = {
        let ids = ["dim_lightbulbs", "realistic_planets", "orange_gradient", "purple_flow", "red_lines"]
        return WallpaperCatalog.all
            .filter { ids.contains($0.id) }
            .map { theme(theme: $0, category: .abstract) }
    }()
    
    private static func theme(theme: WallpaperTheme, category: ThemePackage.ThemeCategory) -> ThemePackage {
        ThemePackage(
            id: theme.id,
            name: theme.name,
            wallpaperTheme: theme,
            isPremium: theme.isPremium,
            category: category
        )
    }
    
    static let all: [ThemePackage] = forYou + nature + abstract
    
    static func filtered(by searchText: String) -> [ThemePackage] {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return all
        }
        let query = searchText.lowercased()
        return all.filter { theme in
            theme.name.lowercased().contains(query) ||
            theme.category.rawValue.lowercased().contains(query)
        }
    }
}

// MARK: - Appearance View (Theme Selection)

struct AppearanceView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @State private var searchText: String = ""
    @State private var selectedCategory: ThemePackage.ThemeCategory? = nil
    
    private var filteredThemes: [ThemePackage] {
        let themes = selectedCategory == nil
            ? ThemePackageCatalog.all
            : ThemePackageCatalog.all.filter { $0.category == selectedCategory }
        
        if searchText.isEmpty {
            return themes
        }
        return ThemePackageCatalog.filtered(by: searchText).filter { theme in
            selectedCategory == nil || theme.category == selectedCategory
        }
    }
    
    private let columns = [
        GridItem(.flexible(minimum: 160), spacing: 14),
        GridItem(.flexible(minimum: 160), spacing: 14)
    ]
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    // Top bar with back button
                    HStack {
                        Button(action: {
                            print("back tapped")
                            router.pop()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(Theme.darkGreenIcon)
                                .frame(width: 44, height: 44)
                                .background(
                                    Circle()
                                        .fill(Theme.whiteButtonBackground)
                                )
                        }
                        .buttonStyle(.plain)
                        
                        Spacer()
                    }
                    .padding(.top, 8)
                    
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Themes")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                        
                        Text("Choose your wallpaper and text style")
                            .font(.system(size: 17))
                            .foregroundColor(Theme.darkGreenBody)
                    }
                    .padding(.top, 4)
                    
                    // Search bar with neumorphic styling
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(Theme.darkGreenIcon)
                            .font(.system(size: 16))
                        
                        TextField("Search themes...", text: $searchText)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.buttonTextDark)
                            .submitLabel(.search)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Theme.whiteButtonBackground)
                    )
                    
                    // Category filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            CategoryChip(
                                title: "All",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }
                            
                            ForEach(ThemePackage.ThemeCategory.allCases, id: \.self) { category in
                                CategoryChip(
                                    title: category.rawValue,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                    
                    // Theme sections (only show if no category filter and no search)
                    if selectedCategory == nil && searchText.isEmpty {
                        // Section 1: For You
                        if !ThemePackageCatalog.forYou.isEmpty {
                            themeSection(
                                title: "For You",
                                subtitle: "Free themes to get started",
                                themes: ThemePackageCatalog.forYou
                            )
                        }
                        
                        // Section 2: Nature
                        if !ThemePackageCatalog.nature.isEmpty {
                            themeSection(
                                title: "Nature",
                                subtitle: "Scenery, flowers & outdoors",
                                themes: ThemePackageCatalog.nature
                            )
                        }
                        
                        // Section 3: Abstract & Colors
                        if !ThemePackageCatalog.abstract.isEmpty {
                            themeSection(
                                title: "Abstract & Colors",
                                subtitle: "Patterns and gradients",
                                themes: ThemePackageCatalog.abstract
                            )
                        }
                    } else {
                        // Filtered themes grid (when searching or filtering)
                        if !filteredThemes.isEmpty {
                            LazyVGrid(columns: columns, spacing: 14) {
                                ForEach(filteredThemes) { theme in
                                    ThemeCard(theme: theme) {
                                        if theme.isPremium && !appState.isPremium {
                                            print("Premium theme tapped - show paywall")
                                            router.push(.premium)
                                        } else {
                                            print("Theme selected: \(theme.name)")
                                            appState.setWallpaper(theme.wallpaperTheme.assetName)
                                            if appState.hapticsEnabled {
                                                #if canImport(UIKit)
                                                let generator = UIImpactFeedbackGenerator(style: .light)
                                                generator.impactOccurred()
                                                #endif
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            // Empty state
                            VStack(spacing: 12) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 48))
                                    .foregroundColor(.secondary.opacity(0.5))
                                
                                Text("No themes found")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        }
                    }
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }
    
    @ViewBuilder
    private func themeSection(title: String, subtitle: String, themes: [ThemePackage]) -> some View {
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
                        ThemeCard(theme: theme) {
                            if theme.isPremium && !appState.isPremium {
                                router.showPremiumSheet = true
                            } else {
                                print("Theme selected: \(theme.name)")
                                appState.setWallpaper(theme.wallpaperTheme.assetName)
                                if appState.hapticsEnabled {
                                    #if canImport(UIKit)
                                    let generator = UIImpactFeedbackGenerator(style: .light)
                                    generator.impactOccurred()
                                    #endif
                                }
                            }
                        }
                        .frame(width: 160)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : Theme.buttonTextDark)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(isSelected ? Theme.darkGreenIcon : Theme.whiteButtonBackground)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Theme Card

struct ThemeCard: View {
    let theme: ThemePackage
    let action: () -> Void
    @EnvironmentObject private var appState: AppState
    
    private var isLocked: Bool {
        theme.isPremium && !appState.isPremium
    }
    
    private var isSelected: Bool {
        appState.selectedWallpaper == theme.wallpaperTheme.assetName
    }
    
    var body: some View {
        Button(action: {
            print("ThemeCard tapped: \(theme.name)")
            action()
        }) {
            VStack(spacing: 0) {
                // Wallpaper preview
                ZStack(alignment: .topTrailing) {
                    Group {
                        if UIImage(named: theme.wallpaperTheme.assetName) != nil {
                            Image(theme.wallpaperTheme.assetName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            LinearGradient(
                                colors: [
                                    Color.gray.opacity(0.3),
                                    Color.gray.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        }
                    }
                    .frame(height: 160)
                    .clipped()
                    
                    // Lock overlay for premium themes
                    if isLocked {
                        ZStack {
                            // Dark overlay
                            Color.black.opacity(0.5)
                            
                            // Gold crown icon
                            VStack(spacing: 8) {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 32, weight: .semibold))
                                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                                    .shadow(color: Color.black.opacity(0.5), radius: 4, x: 0, y: 2)
                                
                                Text("Premium")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    
                    // Selected indicator
                    if isSelected && !isLocked {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(.white)
                                    .background(
                                        Circle()
                                            .fill(Color.blue)
                                            .padding(2)
                                    )
                                    .padding(8)
                            }
                        }
                    }
                    
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                
                // Theme info section
                VStack(alignment: .leading, spacing: 6) {
                    Text(theme.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    HStack(spacing: 4) {
                        Text(isLocked ? "Unlock with Premium" : (isSelected ? "Active" : "Tap to apply"))
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(isLocked ? .orange : .secondary)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        if isSelected && !isLocked {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.blue)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.9))
                )
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.9))
                    .shadow(
                        color: isSelected ? Color.blue.opacity(0.3) : Color.black.opacity(0.1),
                        radius: isSelected ? 10 : 6,
                        x: 0,
                        y: isSelected ? 5 : 3
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        isSelected ? Color.blue : Color.clear,
                        lineWidth: isSelected ? 2 : 0
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
