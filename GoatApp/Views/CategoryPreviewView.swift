//
//  CategoryPreviewView.swift
//  GoatApp
//
//  Full-screen preview of category with 5 sample facts
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct CategoryPreviewView: View {
    let categoryID: String
    let categoryName: String
    
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var settings: SettingsStore
    
    @State private var sampleFacts: [Fact] = []
    @State private var currentIndex: Int = 0
    @State private var isLoading: Bool = true
    @State private var showAddToPreferencesSheet: Bool = false
    @State private var showConfirmation: Bool = false
    @State private var errorMessage: String?
    
    private var totalFacts: Int {
        sampleFacts.count
    }
    
    private var currentFact: Fact? {
        guard currentIndex < sampleFacts.count else { return nil }
        return sampleFacts[currentIndex]
    }
    
    private var progress: Double {
        guard totalFacts > 0 else { return 0 }
        return Double(currentIndex + 1) / Double(totalFacts)
    }
    
    private var isLastFact: Bool {
        currentIndex >= totalFacts - 1
    }
    
    private var isCategoryInPreferences: Bool {
        // Map category name to topic ID and check if it's in preferences
        let topicID = mapCategoryToTopicID(categoryName)
        return appState.selectedInterestTopicIDs.contains(topicID)
    }
    
    // Check if category is premium
    private var isCategoryPremium: Bool {
        // Check if category is General (the only free category)
        let nameLower = categoryName.lowercased()
        let topicIDLower = categoryID.lowercased()
        if nameLower == "general" || topicIDLower == "general" || nameLower.contains("general") {
            return false
        }
        // All other categories are premium
        return true
    }
    
    // Check if user can add this category to feed
    private var canAddToFeed: Bool {
        // Premium users can always add
        if appState.isPremium {
            return true
        }
        // Non-premium users can only add General category
        return !isCategoryPremium
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            if isLoading {
                // Loading state
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.2)
                    Text("Loading sample facts...")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.darkGreenBody)
                }
            } else if let error = errorMessage {
                // Error state
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 48))
                        .foregroundColor(.orange)
                    Text(error)
                        .font(.system(size: 16))
                        .foregroundColor(Theme.darkGreenBody)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    
                    NeumorphicButton("Retry") {
                        loadSampleFacts()
                    }
                }
            } else if sampleFacts.isEmpty {
                // Empty state
                VStack(spacing: 16) {
                    Image(systemName: "tray")
                        .font(.system(size: 48))
                        .foregroundColor(Theme.darkGreenBody)
                    Text("No facts available in this category")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.darkGreenBody)
                    
                    NeumorphicButton("Go Back") {
                        router.pop()
                    }
                }
            } else {
                // Main content
                GeometryReader { geometry in
                    VStack(spacing: 0) {
                        // Close button and progress bar
                        VStack(spacing: 12) {
                            // Header buttons row
                            HStack {
                                Spacer()
                                
                                // Quick "Add to Feed" button (only show if user can add to feed)
                                if canAddToFeed {
                                    Button(action: {
                                        addCategoryToPreferences()
                                    }) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "plus.circle.fill")
                                                .font(.system(size: 14, weight: .semibold))
                                            Text("Add to Feed")
                                                .font(.system(size: 14, weight: .semibold))
                                        }
                                        .foregroundColor(Theme.buttonTextDark)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.white)
                                        .clipShape(Capsule())
                                    }
                                    .padding(.trailing, 8)
                                }
                                
                                // Close button
                                Button(action: {
                                    router.pop()
                                }) {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.black)
                                        .frame(width: 36, height: 36)
                                        .background(Color.white)
                                        .clipShape(Circle())
                                }
                                .padding(.trailing, 16)
                                .padding(.top, 8)
                            }
                            
                            // Progress bar
                            VStack(spacing: 8) {
                                HStack {
                                    Text("Fact \(currentIndex + 1) of \(totalFacts)")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Theme.darkGreenBody)
                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                
                                // Linear progress bar
                                GeometryReader { progressGeo in
                                    ZStack(alignment: .leading) {
                                        // Background
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.gray.opacity(0.2))
                                            .frame(height: 8)
                                        
                                        // Progress fill
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Theme.darkGreenIcon)
                                            .frame(width: progressGeo.size.width * progress, height: 8)
                                    }
                                }
                                .frame(height: 8)
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.top, geometry.safeAreaInsets.top)
                        .background(Color.clear)
                        
                        // Fact content (reuse HomeFeedView layout)
                        if let fact = currentFact {
                            factContentView(fact: fact, geometry: geometry)
                                .gesture(
                                    // Forward-only swipe gesture (blocked on last fact)
                                    DragGesture(minimumDistance: 20)
                                        .onEnded { value in
                                            // Only allow forward swipe (up) if not on last fact
                                            if value.translation.height < -60 && !isLastFact {
                                                nextFact()
                                            }
                                        }
                                )
                                .onChange(of: currentIndex) { _, newIndex in
                                    // Show bottom sheet when reaching last fact
                                    if newIndex >= totalFacts - 1 && !showAddToPreferencesSheet {
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                            showAddToPreferencesSheet = true
                                        }
                                    }
                                }
                                .onAppear {
                                    // If we start on the last fact (e.g., only 1 fact), show sheet
                                    if isLastFact && !showAddToPreferencesSheet && !isLoading {
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                            showAddToPreferencesSheet = true
                                        }
                                    }
                                }
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            // Check if category is premium and already previewed by non-premium user
            if isCategoryPremium && !appState.isPremium && appState.hasPreviewedCategory(categoryID) {
                // Already previewed, redirect to premium paywall
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    router.pop()
                    router.push(.premium)
                }
                return
            }
            
            // Load sample facts on appear (if not already loading)
            if isLoading && sampleFacts.isEmpty {
                loadSampleFacts()
            }
        }
        .sheet(isPresented: $showAddToPreferencesSheet) {
            addToPreferencesBottomSheet
        }
        .alert("Category Added", isPresented: $showConfirmation) {
            Button("OK") {
                showConfirmation = false
            }
        } message: {
            Text("\(categoryName) has been added to your feed preferences.")
        }
        .task {
            loadSampleFacts()
        }
    }
    
    // MARK: - Fact Content View
    
    private func factContentView(fact: Fact, geometry: GeometryProxy) -> some View {
        let safeAreaTop = max(0, geometry.safeAreaInsets.top)
        let safeAreaBottom = max(0, geometry.safeAreaInsets.bottom)
        let progressBarHeight: CGFloat = 80
        let bottomBarHeight: CGFloat = 100
        
        let totalReservedHeight = safeAreaTop + safeAreaBottom + progressBarHeight + bottomBarHeight + 40
        let availableHeight = max(100, geometry.size.height - totalReservedHeight)
        let availableWidth = max(280, min(geometry.size.width - 56, geometry.size.width))
        
        let topSpacerMin = max(0, safeAreaTop + progressBarHeight + 20)
        let bottomSpacerMin = max(0, safeAreaBottom + bottomBarHeight + 20)
        
        let baseFontSize = settings.textSize.homeFontSize
        let spacing: CGFloat = 12
        
        var elementsSpace: CGFloat = 0
        elementsSpace += 18 + 4 // Category row
        // Source text space removed (no author field)
        elementsSpace += spacing + 20 // Buffer
        
        let factTextMaxHeight = max(50, availableHeight - elementsSpace)
        
        return VStack(spacing: 0) {
            Spacer(minLength: topSpacerMin)
            
            VStack(spacing: spacing) {
                // Fact text
                Text(fact.text)
                    .font(.system(size: baseFontSize, weight: .semibold, design: appState.preferredFontStyle.design))
                    .multilineTextAlignment(.center)
                    .foregroundColor(Theme.darkGreenHeading)
                    .lineSpacing(6)
                    .padding(.horizontal, 28)
                    .frame(width: availableWidth, alignment: .center)
                    .frame(maxHeight: factTextMaxHeight - 60)
                    .fixedSize(horizontal: false, vertical: false)
                    .lineLimit(nil)
                    .minimumScaleFactor(0.5)
                    .clipped()
                
                // Category and source row
                HStack(spacing: 8) {
                    Spacer()
                    
                    if let category = DynamicCategoryManager.shared.categories.first(where: { $0.name == fact.category }) {
                        HStack(spacing: 4) {
                            Image(systemName: category.iconName)
                                .font(.caption)
                            Text(category.name)
                                .font(.caption)
                        }
                        .foregroundColor(Theme.darkGreenBody)
                    }
                    
                    Spacer()
                    
                    if let sourceURL = fact.source, !sourceURL.isEmpty, let url = URL(string: sourceURL) {
                        Button(action: {
                            #if os(iOS)
                            UIApplication.shared.open(url)
                            #endif
                        }) {
                            Image(systemName: "info.circle")
                                .font(.caption)
                                .foregroundColor(Theme.darkGreenIcon)
                        }
                    }
                }
                .padding(.horizontal, 28)
                .padding(.top, 4)
                .frame(width: availableWidth, alignment: .center)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .frame(maxHeight: availableHeight)
            
            Spacer(minLength: bottomSpacerMin)
            
            // Bottom action bar (like, share, bookmark)
            bottomActionBar(fact: fact)
                .padding(.bottom, safeAreaBottom)
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
    }
    
    // MARK: - Bottom Action Bar
    
    private func bottomActionBar(fact: Fact) -> some View {
        HStack(spacing: 40) {
            // Share button
            Button {
                handleShare(fact: fact)
            } label: {
                CategoryPreviewIconCircle(systemName: "square.and.arrow.up")
            }
            .accessibilityLabel("Share")
            
            // Like button
            Button {
                appState.toggleLike(factID: fact.id)
                if settings.hapticsEnabled {
                    Haptics.light()
                }
            } label: {
                let isLiked = appState.isLiked(id: fact.id)
                CategoryPreviewIconCircle(systemName: isLiked ? "heart.fill" : "heart")
                    .foregroundColor(isLiked ? AppTheme.accent : AppTheme.textPrimary)
            }
            .accessibilityLabel("Like")
            
            // Bookmark button
            Button {
                // Bookmark functionality (if implemented)
            } label: {
                CategoryPreviewIconCircle(systemName: "bookmark")
            }
            .accessibilityLabel("Bookmark")
        }
        .padding(.vertical, 20)
    }
    
    // MARK: - Add to Preferences Bottom Sheet
    
    private var addToPreferencesBottomSheet: some View {
        VStack(spacing: 24) {
            if isCategoryInPreferences {
                // Already in preferences
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.green)
                    
                    Text("Already in Your Feed")
                        .font(.system(size: 20, weight: .bold))
                    
                    Text("This category is already in your feed preferences.")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("View Feed") {
                        // Navigate to home feed filtered to this category
                        let topicID = mapCategoryToTopicID(categoryName)
                        appState.setFeedFilter(topicID: topicID, subtopicID: nil)
                        router.popToRoot()
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                }
                .padding(32)
            } else {
                // Add to preferences
                VStack(spacing: 16) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(AppTheme.accent)
                    
                    Text("Add \(categoryName) to Your Feed")
                        .font(.system(size: 20, weight: .bold))
                        .multilineTextAlignment(.center)
                    
                    Text("You'll see more facts from this category in your feed.")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    if canAddToFeed {
                        Button("Add to Feed") {
                            addCategoryToPreferences()
                        }
                        .buttonStyle(.borderedProminent)
                        .frame(maxWidth: .infinity)
                    } else {
                        Button("Unlock with Premium") {
                            router.push(.premium)
                        }
                        .buttonStyle(.borderedProminent)
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(32)
            }
        }
        .presentationDetents([.height(250)])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Helper Methods
    
    private func loadSampleFacts() {
        // Mark category as previewed if it's premium and user is not premium (when preview starts)
        if isCategoryPremium && !appState.isPremium {
            appState.markCategoryAsPreviewed(categoryID)
        }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let factRows = try await FactService.shared.getSampleFacts(category: categoryName, limit: 5)
                
                await MainActor.run {
                    // Convert FactRow to Fact
                    sampleFacts = factRows.map { row in
                        Fact(
                            id: row.id.uuidString,
                            text: row.text,
                            category: row.category ?? "General",
                            tags: row.tags ?? [],
                            source: row.source,
                            backgroundStyle: nil,
                            likeCount: nil,
                            userCreated: false,
                            subcategory: row.subcategory,
                            era: row.era,
                            region: row.region,
                            noveltyScore: row.noveltyScore,
                            difficulty: row.difficulty,
                            textHash: row.textHash,
                            rarityBase: row.rarityBase,
                            rarityCurrent: row.rarityCurrent,
                            addictivenessScore: row.addictivenessScore,
                            charCount: row.charCount,
                            wordCount: row.wordCount,
                            sourceId: row.sourceId?.uuidString,
                            currentVersion: row.currentVersion
                        )
                    }
                    
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to load sample facts: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
    
    private func nextFact() {
        guard currentIndex < totalFacts - 1 else { return }
        
        withAnimation(.easeOut(duration: 0.3)) {
            currentIndex += 1
        }
        
        // Show bottom sheet when reaching last fact
        if isLastFact {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showAddToPreferencesSheet = true
            }
        }
    }
    
    private func addCategoryToPreferences() {
        // Check if category is premium and user is not premium
        if isCategoryPremium && !appState.isPremium {
            // Show premium paywall instead of adding to feed
            router.push(.premium)
            return
        }
        
        let topicID = mapCategoryToTopicID(categoryName)
        appState.selectedInterestTopicIDs.insert(topicID)
        appState.persistToDisk() // Persist the change
        
        // Trigger feed refresh by posting notification
        NotificationCenter.default.post(name: .reloadFacts, object: nil)
        
        // Show confirmation message
        showConfirmation = true
        
        // Close the bottom sheet if it's open
        showAddToPreferencesSheet = false
    }
    
    private func handleShare(fact: Fact) {
        let text = fact.text
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
    
    private func mapCategoryToTopic(_ category: String) -> Topic {
        // Map category to Topic enum (simplified mapping)
        // This is used for FeedItem which requires Topic enum
        // The actual category filtering uses topicID
        let normalized = category.lowercased()
        switch normalized {
        case "science", "space", "technology": return .science
        case "animals", "nature", "ocean": return .funFacts
        default: return .funFacts
        }
    }
    
    private func mapCategoryToTopicID(_ category: String) -> String {
        // Use DynamicCategoryManager to get topic ID from Supabase
        if let topicID = DynamicCategoryManager.shared.getTopicID(for: category) {
            return topicID
        }
        // Fallback: generate slug from category name
        return category.lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "[^a-z0-9-]", with: "", options: .regularExpression)
    }
}

// MARK: - Icon Circle Helper

fileprivate struct CategoryPreviewIconCircle: View {
    let systemName: String
    
    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(AppTheme.textPrimary)
            .frame(width: 52, height: 52)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall, style: .continuous))
            .shadow(color: AppTheme.shadowColor, radius: AppTheme.shadowRadius, x: AppTheme.shadowOffset.width, y: AppTheme.shadowOffset.height)
    }
}
