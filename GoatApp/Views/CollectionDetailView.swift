import SwiftUI

struct CollectionDetailView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var supabase: SupabaseService
    @StateObject private var factManager = FactManager.shared
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    
    let collectionID: UUID
    
    @State private var resolvedFacts: [FactItem] = []
    @State private var showRenameSheet = false
    
    private var collection: FactCollection? {
        appState.collections.first(where: { $0.id == collectionID })
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(collection?.name ?? "Collection")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(Theme.darkGreenHeading)
                            
                            if let collection = collection {
                                Text("\(collection.factIDs.count) \(collection.factIDs.count == 1 ? "fact" : "facts")")
                                    .font(.system(size: 14))
                                    .foregroundColor(Theme.darkGreenBody)
                            }
                        }
                        
                        Spacer()
                        
                        // Rename button
                        Button(action: {
                            showRenameSheet = true
                        }) {
                            Image(systemName: "pencil")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Theme.darkGreenIcon)
                                .padding(10)
                                .background(
                                    Circle()
                                        .fill(Theme.whiteButtonBackground)
                                )
                        }
                    }
                    .padding(.top, 12)
                    
                    if resolvedFacts.isEmpty {
                        // Empty state
                        VStack(spacing: 16) {
                            Image(systemName: "bookmark")
                                .font(.system(size: 48))
                                .foregroundColor(Theme.darkGreenBody.opacity(0.6))
                            
                            Text("No facts saved yet")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Theme.darkGreenHeading)
                            
                            Text("Save facts from the Home feed to this collection")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.darkGreenBody)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        // Facts list
                        VStack(spacing: 12) {
                            ForEach(resolvedFacts) { factItem in
                                CollectionFactCard(
                                    factItem: factItem,
                                    collectionID: collectionID,
                                    onTap: {
                                        navigateToFact(factID: factItem.id)
                                    },
                                    onRemove: {
                                        appState.removeFactFromCollection(collectionID: collectionID, factID: factItem.id)
                                        loadFacts()
                                    }
                                )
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
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showRenameSheet = true
                } label: {
                    Text("Rename")
                }
            }
        }
        .onAppear {
            loadFacts()
        }
        .onChange(of: appState.collections) { _, _ in
            loadFacts()
        }
        .onChange(of: appState.userFacts) { _, _ in
            loadFacts()
        }
        .sheet(isPresented: $showRenameSheet) {
            CollectionNamePromptView(collectionID: collectionID)
                .environmentObject(appState)
                .environmentObject(supabase)
        }
    }
    
    private func loadFacts() {
        guard let collection = collection else { return }
        let repo = FactRepository.shared
        var facts: [FactItem] = []
        
        // Resolve each fact ID (newest first since we insert at index 0)
        for factID in collection.factIDs {
            // Use the method that checks both user facts and built-in facts
            if let factItem = repo.fact(by: factID, appState: appState) {
                facts.append(factItem)
            } else {
                print("⚠️ Could not resolve fact with ID: \(factID)")
            }
        }
        
        resolvedFacts = facts
        print("✅ Loaded \(facts.count) facts for collection '\(collection.name)' (expected \(collection.factIDs.count))")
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

private struct CollectionFactCard: View {
    let factItem: FactItem
    let collectionID: UUID
    let onTap: () -> Void
    let onRemove: () -> Void
    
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
            onTap()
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
        .contextMenu {
            Button(role: .destructive) {
                onRemove()
            } label: {
                Label("Remove from Collection", systemImage: "bookmark.slash")
            }
            
            Button {
                appState.toggleLike(factID: factItem.id)
            } label: {
                Label(
                    appState.isLiked(id: factItem.id) ? "Unlike" : "Like",
                    systemImage: appState.isLiked(id: factItem.id) ? "heart.slash" : "heart.fill"
                )
            }
            
            ShareLink(item: shareText(for: factItem)) {
                Label("Share", systemImage: "square.and.arrow.up")
            }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                onRemove()
            } label: {
                Label("Remove", systemImage: "bookmark.slash")
            }
            
            Button {
                appState.toggleLike(factID: factItem.id)
            } label: {
                Label(
                    appState.isLiked(id: factItem.id) ? "Unlike" : "Like",
                    systemImage: appState.isLiked(id: factItem.id) ? "heart.slash" : "heart.fill"
                )
            }
            .tint(.red)
            
            ShareLink(item: shareText(for: factItem)) {
                Label("Share", systemImage: "square.and.arrow.up")
            }
            .tint(.blue)
        }
    }
    
    private func shareText(for factItem: FactItem) -> String {
        var text = factItem.text
        if let source = factItem.source, !source.isEmpty {
            text += " — \(source)"
        }
        return text
    }
}

#Preview {
    NavigationStack {
        CollectionDetailView(collectionID: UUID())
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}

