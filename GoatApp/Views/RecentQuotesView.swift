import SwiftUI

struct RecentQuotesView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @StateObject private var factManager = FactManager.shared
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    
    @State private var resolvedFacts: [FactItem] = []
    
    private let repo = FactRepository.shared
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Recent Facts")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                        
                        Text("Facts you've recently viewed")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.darkGreenBody)
                    }
                    .padding(.top, 12)
                    
                    if resolvedFacts.isEmpty {
                        // Empty state
                        VStack(spacing: 16) {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.system(size: 48))
                                .foregroundColor(Theme.darkGreenBody.opacity(0.6))
                            
                            Text("No recent facts")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Theme.darkGreenHeading)
                            
                            Text("Start exploring facts to see them here")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.darkGreenBody)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        // Facts list
                        VStack(spacing: 12) {
                            ForEach(resolvedFacts) { factItem in
                                RecentFactCard(factItem: factItem) {
                                    navigateToFact(factID: factItem.id)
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
        .onAppear {
            loadFacts()
        }
        .onChange(of: appState.recentFactIDs) { _, _ in
            loadFacts()
        }
    }
    
    private func loadFacts() {
        var facts: [FactItem] = []
        
        // Resolve each fact ID (most recent first)
        for factID in appState.recentFactIDs.reversed() {
            if let factItem = repo.fact(by: factID, appState: appState) {
                facts.append(factItem)
            }
        }
        
        resolvedFacts = facts
    }
    
    private func navigateToFact(factID: String) {
        // Pop to root (Home)
        router.popToRoot()
        
        // Set the fact as current in HomeFeedView's FeedViewModel
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            NotificationCenter.default.post(
                name: .setCurrentFact,
                object: nil,
                userInfo: ["factID": factID]
            )
        }
    }
}

// MARK: - Recent Fact Card

private struct RecentFactCard: View {
    let factItem: FactItem
    let action: () -> Void
    @EnvironmentObject private var appState: AppState
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    
    // Get category name from topicID
    private func getCategoryName(for topicID: String) -> String {
        if let category = categoryManager.categories.first(where: { $0.topicID == topicID }) {
            return category.name
        }
        return "General"
    }
    
    var body: some View {
        Button(action: {
            print("Recent fact tapped: \(factItem.id)")
            action()
        }) {
            VStack(alignment: .leading, spacing: 12) {
                // Fact text
                Text(factItem.text)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // Metadata row
                HStack(spacing: 12) {
                    // Category badge
                    CategoryBadge(
                        categoryName: getCategoryName(for: factItem.topicID),
                        topicID: factItem.topicID
                    )
                    
                    Spacer()
                    
                    // Like indicator
                    if appState.isLiked(id: factItem.id) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                    }
                }
            }
            .padding(16)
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
                radius: 8,
                x: 0,
                y: 2
            )
        }
        .buttonStyle(.plain)
    }
}
