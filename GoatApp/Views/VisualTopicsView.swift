import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct VisualTopicsView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    
    @State private var searchText: String = ""
    @State private var selectedFilter: FilterType = .all
    
    enum FilterType: String, CaseIterable {
        case all = "All"
        case free = "Free"
        case premium = "Premium"
    }
    
    private var filteredCategories: [TopicCategory] {
        var categories = TopicCategoryCatalog.all
        
        // Apply search filter
        if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            categories = TopicCategoryCatalog.filtered(by: searchText)
        }
        
        // Apply premium filter
        switch selectedFilter {
        case .all:
            break
        case .free:
            categories = categories.filter { !$0.isPremium }
        case .premium:
            categories = categories.filter { $0.isPremium }
        }
        
        return categories
    }
    
    var body: some View {
        ZStack {
            CloudBackgroundView(variant: .light)
            
            VStack(spacing: 0) {
                // Top bar
                topBar
                
                // Search bar
                SearchBarView(
                    text: $searchText,
                    placeholder: "Search categories..."
                )
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.top, Theme.Spacing.md)
                
                // Segmented control (optional filter)
                segmentedControl
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.top, Theme.Spacing.md)
                
                // Content
                if filteredCategories.isEmpty {
                    emptyState
                } else {
                    gridView
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarBackground(AppTheme.colors.bg, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            // Close button
            RoundIconButton(systemName: "xmark") {
                router.pop()
            }
            
            Spacer()
            
            // Title
            Text("Categories")
                .font(AppTheme.type.section)
                .foregroundColor(AppTheme.colors.textPrimary)
            
            Spacer()
            
            // Unlock all button
            Button {
                router.push(.premium)
            } label: {
                Text("Unlock all")
                    .font(AppTheme.type.body)
                    .fontWeight(.medium)
                    .foregroundColor(AppTheme.colors.accent)
            }
        }
        .padding(.horizontal, AppTheme.layout.pad)
        .padding(.vertical, 12)
    }
    
    // MARK: - Segmented Control
    private var segmentedControl: some View {
        HStack(spacing: 8) {
            ForEach(FilterType.allCases, id: \.self) { filter in
                Button {
                    withAnimation {
                        selectedFilter = filter
                    }
                } label: {
                    Text(filter.rawValue)
                        .font(AppTheme.type.caption)
                        .fontWeight(.medium)
                        .foregroundColor(selectedFilter == filter ? .white : AppTheme.colors.textPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(selectedFilter == filter ? AppTheme.colors.accent : AppTheme.colors.surface)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Grid View
    private var gridView: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: AppTheme.layout.gap),
                    GridItem(.flexible(), spacing: AppTheme.layout.gap)
                ],
                spacing: AppTheme.layout.gap
            ) {
                ForEach(filteredCategories) { category in
                    IllustrationTile(
                        imageName: category.thumbnailAsset,
                        title: category.title,
                        subtitle: category.subtitle,
                        isLocked: category.isPremium && !appState.isPremium,
                        isSelected: appState.selectedTopicID == category.id
                    ) {
                        if category.isPremium && !appState.isPremium {
                            router.push(.premium)
                        } else {
                            if appState.hapticsEnabled {
                                #if canImport(UIKit)
                                let generator = UIImpactFeedbackGenerator(style: .light)
                                generator.impactOccurred()
                                #endif
                            }
                            appState.setFeedFilter(topicID: category.id, subtopicID: nil)
                            router.popToRoot()
                        }
                    }
                }
            }
            .padding(.horizontal, AppTheme.layout.pad)
            .padding(.top, AppTheme.layout.gap)
            .padding(.bottom, 24)
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(AppTheme.colors.textTertiary)
            Text("No topics found")
                .font(AppTheme.type.section)
                .foregroundColor(AppTheme.colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
