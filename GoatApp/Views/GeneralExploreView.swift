import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct GeneralExploreView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    @State private var trendingCategories: [DynamicCategory] = []
    @State private var isLoadingTrending = false
    @State private var showMyFactsComingSoon = false
    
    // Cached category arrays to prevent recalculation and layout shifts
    @State private var forYouCategories: [TopicCategory] = []
    @State private var fanMadeCategories: [TopicCategory] = []
    @State private var hasLoadedInitialData = false
    @State private var hasInitializedCategoryOrder = false // Track if categories have been initialized with order
    
    // Convert DynamicCategory to TopicCategory for display
    private func dynamicCategoryToTopicCategory(_ category: DynamicCategory) -> TopicCategory {
        TopicCategory(
            id: category.topicID,
            title: category.name,
            subtitle: "\(category.factCount) facts",
            thumbnailAsset: "topic_\(category.name.lowercased().replacingOccurrences(of: " ", with: "_"))_thumb",
            isPremium: category.isPremium
        )
    }
    
    // Update cached categories
    private func updateCachedCategories(forceUpdate: Bool = false) {
        print("📊 GeneralExploreView.updateCachedCategories: Starting update (forceUpdate: \(forceUpdate), hasInitialized: \(hasInitializedCategoryOrder))")
        print("   categoryManager has \(categoryManager.categories.count) categories")
        
        // If categories are already initialized and we're not forcing an update, preserve the order
        if hasInitializedCategoryOrder && !forceUpdate {
            print("   Categories already initialized, preserving order")
            return
        }
        
        // Get personalized categories based on user interests
        let interests = Array(appState.selectedInterestTopicIDs)
        print("   User has \(interests.count) interests: \(interests.joined(separator: ", "))")
        
        var forYouCats = ForYouRecommendationEngine.shared.getForYouCategories(interests: interests, limit: 10)
        print("   For You (after recommendation engine): \(forYouCats.count) categories")
        
        // Fallback: If no categories match interests, show top categories by fact count
        // Temporarily remove minimum fact count filter for debugging
        if forYouCats.isEmpty && !categoryManager.categories.isEmpty {
            print("   For You empty, using fallback - showing top categories")
            forYouCats = Array(categoryManager.categories
                .sorted { $0.factCount > $1.factCount }
                .prefix(10))
            print("   For You (after fallback): \(forYouCats.count) categories")
        }
        // Mark all non-General categories as premium in For You section
        var newForYouCategories = forYouCats.map { category in
            let topicCategory = dynamicCategoryToTopicCategory(category)
            // Ensure all non-General categories are marked as premium
            if topicCategory.id.lowercased() != "general" && !category.name.lowercased().contains("general") {
                return TopicCategory(
                    id: topicCategory.id,
                    title: topicCategory.title,
                    subtitle: topicCategory.subtitle,
                    thumbnailAsset: topicCategory.thumbnailAsset,
                    isPremium: true // Force premium for all non-General categories
                )
            }
            return topicCategory
        }
        // Only shuffle For You categories on initial load
        if !hasInitializedCategoryOrder {
            newForYouCategories = newForYouCategories.shuffled()
        } else {
            // Preserve existing order by matching IDs
            let existingIDs = Set(forYouCategories.map { $0.id })
            let newIDs = Set(newForYouCategories.map { $0.id })
            if existingIDs == newIDs {
                // Same categories, preserve order
                newForYouCategories = newForYouCategories.sorted { cat1, cat2 in
                    let index1 = forYouCategories.firstIndex(where: { $0.id == cat1.id }) ?? Int.max
                    let index2 = forYouCategories.firstIndex(where: { $0.id == cat2.id }) ?? Int.max
                    return index1 < index2
                }
            }
        }
        forYouCategories = newForYouCategories
        print("   For You section will display: \(forYouCategories.count) categories")
        
        // Fan Made section: Random selection of categories (excluding General), shuffled
        var fanMadeCats = categoryManager.categories
            .filter { category in
                // Exclude General category
                let nameLower = category.name.lowercased()
                let idLower = category.topicID.lowercased()
                return nameLower != "general" && !nameLower.contains("general") && idLower != "general"
            }
        
        // Only shuffle Fan Made categories on initial load
        if !hasInitializedCategoryOrder {
            fanMadeCats = fanMadeCats.shuffled()
        } else {
            // Preserve existing order by matching IDs
            let existingIDs = Set(fanMadeCategories.map { $0.id })
            let currentIDs = Set(fanMadeCats.map { $0.topicID })
            if existingIDs == currentIDs {
                // Same categories, preserve order
                fanMadeCats = fanMadeCats.sorted { cat1, cat2 in
                    let index1 = fanMadeCategories.firstIndex(where: { $0.id == cat1.topicID }) ?? Int.max
                    let index2 = fanMadeCategories.firstIndex(where: { $0.id == cat2.topicID }) ?? Int.max
                    return index1 < index2
                }
            } else {
                // New categories added, shuffle only new ones
                fanMadeCats = fanMadeCats.shuffled()
            }
        }
        
        let fanMadeCatsLimited = fanMadeCats.prefix(15) // Limit to 15 categories
        
        // Fallback: If no categories available, use all categories (excluding General) shuffled
        if fanMadeCatsLimited.isEmpty && !categoryManager.categories.isEmpty {
            print("   Fan Made empty, using fallback - showing all categories (excluding General)")
            fanMadeCats = categoryManager.categories
                .filter { category in
                    let nameLower = category.name.lowercased()
                    let idLower = category.topicID.lowercased()
                    return nameLower != "general" && !nameLower.contains("general") && idLower != "general"
                }
            if !hasInitializedCategoryOrder {
                fanMadeCats = fanMadeCats.shuffled()
            }
            let fallbackLimited = fanMadeCats.prefix(15)
            fanMadeCats = Array(fallbackLimited)
        } else {
            fanMadeCats = Array(fanMadeCatsLimited)
        }
        
        // Mark all Fan Made categories as premium (except General, which is already filtered out)
        fanMadeCategories = fanMadeCats.map { category in
            let topicCategory = dynamicCategoryToTopicCategory(category)
            // Ensure all categories are marked as premium (General is already excluded)
            return TopicCategory(
                id: topicCategory.id,
                title: topicCategory.title,
                subtitle: topicCategory.subtitle,
                thumbnailAsset: topicCategory.thumbnailAsset,
                isPremium: true // All Fan Made categories are premium
            )
        }
        print("   Fan Made section will display: \(fanMadeCategories.count) categories")
        
        // Mark as initialized after first load
        if !hasInitializedCategoryOrder {
            hasInitializedCategoryOrder = true
            print("   Category order initialized - will preserve order on future updates")
        }
        
        print("📊 GeneralExploreView.updateCachedCategories: Update complete")
    }
    
    // Helper to extract fact count from subtitle
    private func extractFactCount(from subtitle: String) -> String {
        // Subtitle format: "X facts" or just "X"
        if let number = subtitle.components(separatedBy: " ").first {
            return number
        }
        return subtitle
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AppBackground()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Explore Topics")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(Theme.darkGreenHeading)
                            
                            Text("Discover and explore different topics")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.darkGreenBody)
                        }
                        .padding(.top, 12)
                        
                        // 2x2 Grid of Quick Square Tiles (Perfect Squares, No Overlap)
                        // Use fixed frame to prevent layout adjustments on load
                        VStack(spacing: 14) {
                            HStack(spacing: 14) {
                                QuickSquareTile(
                                    title: "Recent Facts",
                                    assetName: "tile_recent_facts",
                                    badgeCount: nil,
                                    isPremium: true
                                ) {
                                    print("Recent Facts tapped")
                                    if appState.isPremium {
                                        router.push(.recentQuotes)
                                    } else {
                                        router.showPremiumSheet = true
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                
                                QuickSquareTile(
                                    title: "Search",
                                    assetName: "tile_search",
                                    badgeCount: categoryManager.categories.filter { $0.factCount >= 5 }.count
                                ) {
                                    print("Search tapped")
                                    router.push(.searchTopics)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            
                            HStack(spacing: 14) {
                                QuickSquareTile(
                                    title: "Collections",
                                    assetName: "tile_collections",
                                    badgeCount: appState.collections.count,
                                    badgeTint: Theme.forestGreen,
                                    isPremium: true
                                ) {
                                    print("Collections tapped")
                                    if appState.isPremium {
                                        router.push(.collections)
                                    } else {
                                        router.showPremiumSheet = true
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                
                                QuickSquareTile(
                                    title: "My Facts",
                                    assetName: "tile_my_facts",
                                    badgeCount: appState.userFacts.count,
                                    isPremium: true
                                ) {
                                    print("My Facts tapped")
                                    if appState.isPremium {
                                        showMyFactsComingSoon = true
                                    } else {
                                        router.showPremiumSheet = true
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: max(200, (geometry.size.width - 32 - 14) / 2 * 2 + 14)) // Fixed height: 2 rows with spacing, ensure positive
                    .padding(.top, 8)
                    
                    // Category Sections - Always render with fixed heights to prevent layout shifts
                    // For You Section (personalized based on user interests)
                    categorySection(
                        title: "For You",
                        iconName: "sparkles",
                        categories: forYouCategories,
                        isLoading: categoryManager.isLoading && !hasLoadedInitialData
                    )
                    
                    // Trending Categories Section
                    trendingCategoriesSection
                    
                    // Fan Made Section (random selection of categories, excluding General)
                    categorySection(
                        title: "Fan Made",
                        iconName: "star.fill",
                        categories: fanMadeCategories,
                        isLoading: categoryManager.isLoading && !hasLoadedInitialData
                    )
                    
                    Spacer(minLength: 24)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Coming soon", isPresented: $showMyFactsComingSoon) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("My Facts is coming soon.")
        }
        .onAppear {
            print("📱 GeneralExploreView: onAppear - categoryManager has \(categoryManager.categories.count) categories")
            // Immediately update categories if already loaded (synchronous, no animation)
            if !categoryManager.categories.isEmpty {
                if !hasLoadedInitialData {
                    // First load - update without animation
                    print("📱 GeneralExploreView: First load, updating cached categories")
                    updateCachedCategories()
                    hasLoadedInitialData = true
                } else {
                    // Subsequent appearances - don't update categories to preserve order
                    print("📱 GeneralExploreView: Subsequent appearance, preserving category order")
                    // Only update if categories haven't been initialized yet
                    if !hasInitializedCategoryOrder {
                        updateCachedCategories()
                    }
                }
            } else {
                // If categories are empty, force refresh
                print("📱 GeneralExploreView: Categories empty, forcing refresh")
                Task {
                    await categoryManager.loadCategories()
                    print("📱 GeneralExploreView: After load, categoryManager has \(categoryManager.categories.count) categories")
                    if !categoryManager.categories.isEmpty {
                        updateCachedCategories()
                        hasLoadedInitialData = true
                    }
                }
            }
            // Always try to load trending categories on appear
            if trendingCategories.isEmpty {
                Task {
                    await loadTrendingCategories()
                }
            }
        }
        .task {
            // Always try to load categories if empty
            if categoryManager.categories.isEmpty {
                print("📱 GeneralExploreView: task - Loading categories (empty)")
                await categoryManager.loadCategories()
            }
            // Load data asynchronously if needed (only if not already loaded)
            if !hasLoadedInitialData {
                print("📱 GeneralExploreView: task - Loading initial data")
                await loadInitialDataIfNeeded()
            }
            // Always load trending categories (they update daily)
            await loadTrendingCategories()
        }
        .onChange(of: categoryManager.categories) { oldCategories, newCategories in
            // Update when categories are loaded from Supabase
            print("📱 GeneralExploreView: categories changed from \(oldCategories.count) to \(newCategories.count)")
            if !newCategories.isEmpty {
                print("📱 GeneralExploreView: Updating cached categories due to category change")
                // Only force update if categories actually changed (new categories added/removed)
                let oldIDs = Set(oldCategories.map { $0.topicID })
                let newIDs = Set(newCategories.map { $0.topicID })
                let forceUpdate = oldIDs != newIDs || !hasInitializedCategoryOrder
                updateCachedCategories(forceUpdate: forceUpdate)
                if !hasLoadedInitialData {
                    hasLoadedInitialData = true
                }
                // Reload trending categories when categories are available
                if trendingCategories.isEmpty {
                    Task {
                        await loadTrendingCategories()
                    }
                }
            }
        }
        .onChange(of: appState.selectedInterestTopicIDs) { _, _ in
            // Update "For You" section when user preferences change
            // Force update since user preferences changed
            updateCachedCategories(forceUpdate: true)
        }
    }
    
    private func loadInitialDataIfNeeded() async {
        // If already loaded, just update cache
        if hasLoadedInitialData {
            await MainActor.run {
                withAnimation(.none) {
                    updateCachedCategories()
                }
            }
            return
        }
        
        // If categories are already loaded (from app launch), just update cache
        if !categoryManager.categories.isEmpty {
            await MainActor.run {
                withAnimation(.none) {
                    updateCachedCategories()
                    hasLoadedInitialData = true
                }
            }
        } else {
            // Otherwise load them
            await loadInitialData()
        }
    }
    
    private func loadInitialData() async {
        // Load categories first (may already be loaded from app launch)
        if categoryManager.categories.isEmpty {
            await categoryManager.loadCategories()
        }
        
        // Update cached categories without animation to prevent layout shifts
        await MainActor.run {
            withAnimation(.none) {
                updateCachedCategories()
            }
        }
        
        // Load trending categories
        await loadTrendingCategories()
        
        // Mark as loaded
        await MainActor.run {
            withAnimation(.none) {
                hasLoadedInitialData = true
            }
        }
    }
    
    // MARK: - Trending Categories Section
    
    private var trendingCategoriesSection: some View {
        // Map trending categories and ensure all non-General categories are premium
        // Keep order based on trending score from database (no shuffling)
        let trendingTopicCategories = trendingCategories.map { category -> TopicCategory in
            let topicCategory = dynamicCategoryToTopicCategory(category)
            // Ensure all non-General categories are marked as premium
            if topicCategory.id.lowercased() != "general" && !category.name.lowercased().contains("general") {
                return TopicCategory(
                    id: topicCategory.id,
                    title: topicCategory.title,
                    subtitle: topicCategory.subtitle,
                    thumbnailAsset: topicCategory.thumbnailAsset,
                    isPremium: true // Force premium for all non-General categories
                )
            }
            return topicCategory
        }
        // No shuffling - maintain order from database based on user engagement
        
        return categorySection(
            title: "Trending",
            iconName: "flame.fill",
            categories: trendingTopicCategories,
            isLoading: isLoadingTrending
        )
    }
    
    private func loadTrendingCategories() async {
        await MainActor.run {
            isLoadingTrending = true
        }
        
        // Ensure categories are loaded first
        if categoryManager.categories.isEmpty {
            await categoryManager.loadCategories()
        }
        
        // Load trending categories asynchronously - don't block initial display
        // Fallback is handled in getTrendingCategories automatically
        do {
            let categories = try await categoryManager.getTrendingCategories(limit: 10)
            await MainActor.run {
                trendingCategories = categories
                isLoadingTrending = false
                print("📱 GeneralExploreView: Loaded \(categories.count) trending categories")
            }
        } catch {
            print("⚠️ GeneralExploreView: Failed to load trending categories: \(error)")
            // Fallback is handled in getTrendingCategories, but ensure we have something
            await MainActor.run {
                // Use top categories as final fallback if getTrendingCategories didn't return any
                if trendingCategories.isEmpty && !categoryManager.categories.isEmpty {
                    // Use a lower threshold for trending fallback to ensure we always have content
                    let fallback = Array(categoryManager.categories
                        .filter { $0.factCount >= 1 } // Lower threshold for trending
                        .sorted { $0.factCount > $1.factCount }
                        .prefix(10))
                    trendingCategories = fallback
                    print("📱 GeneralExploreView: Using fallback - \(fallback.count) trending categories")
                }
                isLoadingTrending = false
            }
        }
    }
    
    // MARK: - Category Section Helper
    
    @ViewBuilder
    private func categorySection(title: String, iconName: String, categories: [TopicCategory], isLoading: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section header with icon - tappable (requirement 10c)
            Button(action: {
                // Navigate to full category list for this section
                let sectionType: SectionType = {
                    switch title {
                    case "For You": return .forYou
                    case "Trending": return .trending
                    case "Fan Made": return .fanMade
                    case "Free Today": return .freeToday // Kept for backward compatibility
                    case "Premium Only": return .premiumOnly // Kept for backward compatibility
                    default: return .forYou
                    }
                }()
                router.push(.categorySectionList(sectionTitle: title, sectionType: sectionType))
            }) {
                HStack(spacing: 8) {
                    Image(systemName: iconName)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Theme.darkGreenIcon)
                    
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Theme.darkGreenHeading)
                    
                    Spacer()
                    
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                            .tint(Theme.darkGreenBody)
                    } else {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.darkGreenBody)
                    }
                }
            }
            .buttonStyle(.plain)
            .frame(height: 28) // Fixed height for header
            
            // Content: categories or empty state - fixed height container
            // Use negative horizontal padding to allow ScrollView to extend to edges
            ZStack {
                if isLoading {
                    // Loading state
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(0..<3, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color.gray.opacity(0.1))
                                    .frame(width: 160, height: 180)
                                    .overlay(
                                        ProgressView()
                                            .scaleEffect(0.8)
                                    )
                            }
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                        .padding(.vertical, 4)
                    }
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, -16) // Extend to edges
                } else if categories.isEmpty {
                    // Empty state - show placeholder buttons (requirement 5c)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(0..<3, id: \.self) { _ in
                                CategoryPlaceholderButton()
                            }
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                        .padding(.vertical, 4)
                    }
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, -16) // Extend to edges
                } else {
                    // Categories carousel with album-like buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                            ForEach(categories) { category in
                                CategoryAlbumButton(
                                    categoryName: category.title,
                                    categoryID: category.id,
                                    isPremium: category.isPremium,
                                    factCount: extractFactCount(from: category.subtitle)
                                ) {
                                    print("Category tapped: \(category.title)")
                                    // Check if category is premium and user is not premium
                                    if category.isPremium && !appState.isPremium {
                                        // Check if category has already been previewed
                                        if appState.hasPreviewedCategory(category.id) {
                                            // Already previewed, show premium paywall
                                            router.showPremiumSheet = true
                                        } else {
                                            // Not previewed yet, allow one-time preview
                                            router.push(.categoryPreview(categoryID: category.id, categoryName: category.title))
                                        }
                                    } else {
                                        // Premium user or free category, navigate to preview
                                        router.push(.categoryPreview(categoryID: category.id, categoryName: category.title))
                                    }
                                }
                                .fixedSize()
                            }
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                        .padding(.vertical, 4)
                    }
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, -16) // Extend to edges to prevent cutoff
                }
            }
            .frame(height: 200) // Fixed height for content area to prevent layout shifts
        }
        .id("\(title)-section") // Stable ID that doesn't change with content
    }
}

// MARK: - Tile Art Image (Uniform Art Display)

struct TileArtImage: View {
    let assetName: String
    
    var body: some View {
        Group {
            if UIImage(named: assetName) != nil {
                Image(assetName)
                    .resizable()
                    .scaledToFit() // Makes the illustration sit uniformly in the padded box
            } else {
                ZStack {
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.35),
                            Color.white.opacity(0.10)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Text(assetName)
                        .font(.caption2)
                        .foregroundColor(.black.opacity(0.35))
                        .multilineTextAlignment(.center)
                }
            }
        }
    }
}

// MARK: - Quick Square Tile

struct QuickSquareTile: View {
    let title: String
    let assetName: String
    let badgeCount: Int?
    let badgeTint: Color?
    let isPremium: Bool
    let action: () -> Void
    @EnvironmentObject private var appState: AppState
    
    init(title: String, assetName: String, badgeCount: Int? = nil, badgeTint: Color? = nil, isPremium: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.assetName = assetName
        self.badgeCount = badgeCount
        self.badgeTint = badgeTint
        self.isPremium = isPremium
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            print("QuickSquareTile tapped: \(title)")
            action()
        }) {
            ZStack(alignment: .bottomLeading) {
                // BACKGROUND (uniform)
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Theme.whiteButtonBackground)
                
                // ART (uniform box)
                TileArtImage(assetName: assetName)
                    .padding(18) // Forces consistent "art scale"
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                
                // TITLE PILL (uniform placement)
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.buttonTextDark)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.86))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .padding(10)
                
                // Category count badge (top right)
                if let count = badgeCount, count > 0 {
                    VStack {
                        HStack {
                            Spacer()
                            Text("\(count)")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule()
                                        .fill(Theme.darkGreenIcon)
                                )
                                .overlay(
                                    Capsule()
                                        .stroke(Color.white, lineWidth: 1.5)
                                )
                                .padding(8)
                        }
                        Spacer()
                    }
                }
                
                // Premium crown icon overlay (top-right corner, only for non-premium users)
                if isPremium && !appState.isPremium {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "crown.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                                .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 1)
                                .padding(6)
                                .background(
                                    Circle()
                                        .fill(Color.black.opacity(0.6))
                                )
                                .padding(8)
                        }
                        Spacer()
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .aspectRatio(1, contentMode: .fill) // Use fill instead of fit to prevent resizing
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Category Tile Card

struct CategoryTileCard: View {
    let category: TopicCategory
    let action: () -> Void
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        Button(action: {
            print("CategoryTileCard tapped: \(category.title)")
            action()
        }) {
            VStack(alignment: .leading, spacing: 8) {
                // Category image/thumbnail
                ZStack {
                    if UIImage(named: category.thumbnailAsset) != nil {
                        Image(category.thumbnailAsset)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 100)
                            .clipped()
                    } else {
                        // Placeholder
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.mint.opacity(0.3),
                                        Color.teal.opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 100)
                            .overlay(
                                Image(systemName: "book.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.mint.opacity(0.6))
                            )
                    }
                    
                    // Premium crown overlay (gold crown for non-premium users)
                    if category.isPremium && !appState.isPremium {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                                    .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 1)
                                    .padding(6)
                                    .background(
                                        Circle()
                                            .fill(Color.black.opacity(0.6))
                                    )
                                    .padding(8)
                            }
                            Spacer()
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                
                // Category info
            VStack(alignment: .leading, spacing: 4) {
                    Text(category.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(category.subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.9))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
            )
            .shadow(
                color: Color.black.opacity(0.06),
                radius: 6,
                x: 0,
                y: 2
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Category Album Button

struct CategoryAlbumButton: View {
    let categoryName: String
    let categoryID: String
    let isPremium: Bool
    let factCount: String
    let action: () -> Void
    @EnvironmentObject private var appState: AppState
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    @State private var isPressed = false
    @State private var showPreviewInfo = false
    
    // Get category icon from DynamicCategoryManager (which gets it from Supabase)
    private var categoryIcon: String {
        // Try to find category by name first
        if let category = categoryManager.categories.first(where: { $0.name == categoryName }) {
            return category.iconName
        }
        // Fallback: try by topicID
        if let category = categoryManager.categories.first(where: { $0.topicID == categoryID }) {
            return category.iconName
        }
        // Final fallback: use DynamicCategoryManager's getIconName method
        return categoryManager.getIconName(for: categoryName)
    }
    
    var body: some View {
        Button(action: {
            print("CategoryAlbumButton tapped: \(categoryName)")
            action()
        }) {
            ZStack(alignment: .top) {
                // Background container
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Theme.whiteButtonBackground)
                
                VStack(spacing: 0) {
                    // Icon on top - background goes to top of container
                    ZStack {
                        // Background - fills entire upper portion, extends to top
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.15, green: 0.35, blue: 0.28).opacity(0.3),
                                        Color(red: 0.12, green: 0.30, blue: 0.24).opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 90) // Fills upper portion
                        
                        // Icon with darker green color
                        Image(systemName: categoryIcon)
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(Color(red: 0.15, green: 0.35, blue: 0.28)) // Darker green
                        
                        // Premium crown overlay (gold crown for non-premium users)
                        if isPremium && !appState.isPremium {
                            VStack {
                                HStack {
                                    Spacer()
                                    Image(systemName: "crown.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                                        .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 1)
                                        .padding(6)
                                        .background(
                                            Circle()
                                                .fill(Color.black.opacity(0.6))
                                        )
                                        .padding(8)
                                }
                                Spacer()
                            }
                        }
                    }
                    
                    // Category name and preview indicators below
                    VStack(spacing: 4) {
                        Text(categoryName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.buttonTextDark) // Dark gray for better readability
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                        
                        // Preview indicators for premium categories (non-premium users only)
                        if isPremium && !appState.isPremium {
                            let hasPreviewed = appState.hasPreviewedCategory(categoryID)
                            let previewsLeft = hasPreviewed ? 0 : 1
                            
                            HStack(spacing: 6) {
                                // Preview count text
                                Text("previews left: \(previewsLeft)")
                                    .font(.system(size: 9, weight: .medium))
                                    .foregroundColor(Theme.buttonTextDark.opacity(0.7))
                                
                                // Info icon button
                                Button(action: {
                                    showPreviewInfo = true
                                }) {
                                    Image(systemName: "info.circle.fill")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundColor(Theme.buttonTextDark.opacity(0.7))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(width: 100)
                    .padding(.top, 12)
                    .padding(.bottom, 12)
                }
            }
            .frame(width: 120)
            .shadow(
                color: Color.black.opacity(0.1),
                radius: 8,
                x: 0,
                y: 4
            )
            .scaleEffect(isPressed ? 0.95 : 1.0) // Press animation (requirement 11b)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .buttonStyle(.plain)
        .alert("Preview Information", isPresented: $showPreviewInfo) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Preview 1 fact from this premium category. After previewing, unlock with Premium for unlimited access to all facts.")
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
}

// MARK: - Category Placeholder Button

struct CategoryPlaceholderButton: View {
    var body: some View {
        VStack(spacing: 12) {
            // Placeholder icon
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.gray.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "square.dashed")
                    .font(.system(size: 32, weight: .light))
                    .foregroundColor(.gray.opacity(0.4))
            }
            
            // Placeholder text
            VStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 60, height: 12)
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.15))
                    .frame(width: 40, height: 10)
            }
        }
        .padding(12)
        .frame(width: 120)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.5))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.gray.opacity(0.1), lineWidth: 1)
        )
    }
}

