//
//  CategorySectionListView.swift
//  GoatApp
//
//  Full list view showing all categories for a specific section
//

import SwiftUI

struct CategorySectionListView: View {
    let sectionTitle: String
    let sectionType: SectionType
    
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    @State private var trendingCategories: [DynamicCategory] = []
    @State private var isLoadingTrending = false
    
    private var sectionCategories: [DynamicCategory] {
        let interests = Array(appState.selectedInterestTopicIDs)
        
        switch sectionType {
        case .forYou:
            return categoryManager.getForYouCategories(interests: interests, limit: 100).shuffled()
        case .trending:
            // Keep trending categories in order based on user engagement (no shuffling)
            return trendingCategories
        case .fanMade:
            // Fan Made: Random selection of categories (excluding General), shuffled
            let fanMadeCats = categoryManager.categories
                .filter { category in
                    // Exclude General category
                    let nameLower = category.name.lowercased()
                    let idLower = category.topicID.lowercased()
                    return nameLower != "general" && !nameLower.contains("general") && idLower != "general"
                }
                .shuffled() // Random shuffle
            // Fallback: If no categories available, use all categories (excluding General) shuffled
            if fanMadeCats.isEmpty && !categoryManager.categories.isEmpty {
                return categoryManager.categories
                    .filter { category in
                        let nameLower = category.name.lowercased()
                        let idLower = category.topicID.lowercased()
                        return nameLower != "general" && !nameLower.contains("general") && idLower != "general"
                    }
                    .shuffled()
            }
            return fanMadeCats
        case .freeToday:
            return categoryManager.getFeaturedCategories(limit: 100) // Kept for backward compatibility
        case .premiumOnly:
            return categoryManager.getPremiumCategories(limit: 100) // Kept for backward compatibility
        }
    }
    
    private func dynamicCategoryToTopicCategory(_ category: DynamicCategory) -> TopicCategory {
        let topicCategory = TopicCategory(
            id: category.topicID,
            title: category.name,
            subtitle: "\(category.factCount) facts",
            thumbnailAsset: "topic_\(category.name.lowercased().replacingOccurrences(of: " ", with: "_"))_thumb",
            isPremium: category.isPremium
        )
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
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text(sectionTitle)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                        
                        Text("\(sectionCategories.count) categories")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.darkGreenBody)
                    }
                    .padding(.top, 12)
                    
                    // Categories Grid
                    if sectionCategories.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "tray")
                                .font(.system(size: 48))
                                .foregroundColor(Theme.darkGreenBody.opacity(0.5))
                            
                            Text("No categories available")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Theme.darkGreenBody)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ],
                            spacing: 12
                        ) {
                            ForEach(sectionCategories) { category in
                                let topicCategory = dynamicCategoryToTopicCategory(category)
                                CategoryAlbumButton(
                                    categoryName: topicCategory.title,
                                    categoryID: topicCategory.id,
                                    isPremium: topicCategory.isPremium,
                                    factCount: "\(category.factCount)"
                                ) {
                                    if category.isPremium && !appState.isPremium {
                                        router.push(.premium)
                                    } else {
                                        router.push(.categoryPreview(categoryID: topicCategory.id, categoryName: topicCategory.title))
                                    }
                                }
                            }
                        }
                    }
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            // Load trending categories if this is the trending section
            if sectionType == .trending {
                await loadTrendingCategories()
            }
        }
    }
    
    private func loadTrendingCategories() async {
        isLoadingTrending = true
        defer { isLoadingTrending = false }
        
        // Load trending categories asynchronously - don't block initial display
        // Fallback is handled automatically in getTrendingCategories
        do {
            let categories = try await categoryManager.getTrendingCategories(limit: 100)
            await MainActor.run {
                trendingCategories = categories
                print("📱 CategorySectionListView: Loaded \(categories.count) trending categories")
            }
        } catch {
            print("⚠️ CategorySectionListView: Failed to load trending categories: \(error)")
            // Fallback is handled in getTrendingCategories, but ensure we have something
            await MainActor.run {
                // Fallback will be returned from getTrendingCategories automatically
                if trendingCategories.isEmpty {
                    let fallback = Array(categoryManager.categories
                        .filter { $0.factCount >= 5 }
                        .sorted { $0.factCount > $1.factCount }
                        .prefix(100))
                    trendingCategories = fallback
                }
            }
        }
    }
}
