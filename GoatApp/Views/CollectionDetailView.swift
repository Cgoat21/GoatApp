import SwiftUI

struct CollectionDetailView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @StateObject private var factManager = FactManager.shared
    
    let collectionID: UUID
    
    @State private var resolvedFacts: [FactItem] = []
    @State private var showRenameSheet = false
    
    private var collection: FactCollection? {
        appState.collections.first(where: { $0.id == collectionID })
    }
    
    var body: some View {
        List {
            if resolvedFacts.isEmpty {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: "bookmark")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No facts saved yet")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text("Save facts from the Home feed to this collection.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                }
            } else {
                ForEach(resolvedFacts) { factItem in
                    CollectionFactRow(factItem: factItem, collectionID: collectionID)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                appState.removeFactFromCollection(collectionID: collectionID, factID: factItem.id)
                                loadFacts()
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
                        .onTapGesture {
                            navigateToFact(factID: factItem.id)
                        }
                }
            }
        }
        .navigationTitle(collection?.name ?? "Collection")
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
        .onChange(of: appState.collections) {
            loadFacts()
        }
        .sheet(isPresented: $showRenameSheet) {
            CollectionNamePromptView(collectionID: collectionID)
                .environmentObject(appState)
        }
    }
    
    private func loadFacts() {
        guard let collection = collection else { return }
        let repo = FactRepository.shared
        var facts: [FactItem] = []
        
        // Resolve each fact ID (newest first since we insert at index 0)
        for factID in collection.factIDs {
            if let factItem = repo.fact(by: factID, from: factManager.facts, appState: appState) {
                facts.append(factItem)
            }
        }
        
        resolvedFacts = facts
    }
    
    private func shareText(for factItem: FactItem) -> String {
        var text = factItem.text
        if let source = factItem.source, !source.isEmpty {
            text += " — \(source)"
        }
        return text
    }
    
    private func navigateToFact(factID: String) {
        // Pop to root (Home)
        router.popToRoot()
        
        // Set the fact as current in HomeFeedView's FeedViewModel
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            NotificationCenter.default.post(
                name: NSNotification.Name("SetCurrentFact"),
                object: nil,
                userInfo: ["factID": factID]
            )
        }
    }
}

private struct CollectionFactRow: View {
    let factItem: FactItem
    let collectionID: UUID
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(factItem.text)
                    .font(.system(size: 16, weight: .medium))
                    .lineLimit(3)
                    .foregroundStyle(.primary)
                
                HStack(spacing: 8) {
                    // Topic label
                    if let topic = TopicsCatalog.topic(withID: factItem.topicID) {
                        Label(topic.title, systemImage: topic.icon)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    // Heart icon if liked
                    if appState.isLiked(id: factItem.id) {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        CollectionDetailView(collectionID: UUID())
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}

