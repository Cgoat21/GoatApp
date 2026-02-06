import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct SearchTopicsView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    @State private var searchText: String = ""
    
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
    
    // Get all categories from DynamicCategoryManager, filtered by minimum 5 facts
    private var allCategories: [TopicCategory] {
        categoryManager.categories
            .filter { $0.factCount >= 5 } // Filter by minimum 5 facts
            .map { dynamicCategoryToTopicCategory($0) }
    }
    
    // Filter categories by search text
    private var filteredCategories: [TopicCategory] {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return allCategories
        }
        let lowercased = searchText.lowercased()
        return allCategories.filter { category in
            category.title.lowercased().contains(lowercased)
        }
    }
    
    var body: some View {
        ZStack {
            AppBackground()
                .allowsHitTesting(false)
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Search Categories")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                        
                        Text("Find categories by name or description")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.darkGreenBody)
                    }
                    .padding(.top, 12)
                    
                    // Search Bar with neumorphic styling
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(Theme.darkGreenIcon)
                            .font(.system(size: 16))
                        
                        TextField("Search categories...", text: $searchText)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.buttonTextDark)
                            .submitLabel(.search)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Theme.whiteButtonBackground)
                    )
                    .zIndex(100)
                    
                    // Categories Grid - Adaptive 3-4 columns
                    if !filteredCategories.isEmpty {
                        GeometryReader { geometry in
                            let screenWidth = geometry.size.width
                            let columnCount = screenWidth < 400 ? 3 : 4
                            let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: columnCount)
                            
                            LazyVGrid(
                                columns: columns,
                                spacing: 8
                            ) {
                                ForEach(filteredCategories) { category in
                                    CategoryAlbumButton(
                                        categoryName: category.title,
                                        categoryID: category.id,
                                        isPremium: category.isPremium,
                                        factCount: extractFactCount(from: category.subtitle)
                                    ) {
                                        print("Category tapped: \(category.title)")
                                        // Navigate to category preview (same as Explore page)
                                        if category.isPremium && !appState.isPremium {
                                            router.push(.premium)
                                        } else {
                                            router.push(.categoryPreview(categoryID: category.id, categoryName: category.title))
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                    } else {
                        // Empty state
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 48))
                                .foregroundColor(Theme.darkGreenBody.opacity(0.5))
                            
                            Text("No categories found")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Theme.darkGreenBody)
                            
                            Text("Try a different search term")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.darkGreenBody.opacity(0.7))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    }
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // Helper to extract fact count from subtitle
    private func extractFactCount(from subtitle: String) -> String {
        if let number = subtitle.components(separatedBy: " ").first {
            return number
        }
        return subtitle
    }
}

#Preview {
    NavigationStack {
        SearchTopicsView()
            .environmentObject(Router())
            .environmentObject(AppState())
    }
}

