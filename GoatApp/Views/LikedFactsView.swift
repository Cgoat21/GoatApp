import SwiftUI

struct LikedFactsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @StateObject private var factManager = FactManager.shared
    @State private var resolvedFacts: [FactItem] = []
    @State private var searchText: String = ""
    @State private var showClearConfirmation = false
    
    private var filteredFacts: [FactItem] {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return resolvedFacts
        }
        return resolvedFacts.filter { factItem in
            factItem.text.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        List {
            if resolvedFacts.isEmpty {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: "heart")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No liked facts yet")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text("Tap the heart on a fact to save it here.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                }
            } else {
                ForEach(filteredFacts) { factItem in
                    LikedFactRow(factItem: factItem)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                appState.toggleLike(factID: factItem.id)
                                loadFacts()
                            } label: {
                                Label("Unlike", systemImage: "heart.slash")
                            }
                            
                            ShareLink(item: shareText(for: factItem)) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            .tint(.blue)
                        }
                        .onTapGesture {
                            // Navigate to Home and set this fact as current
                            navigateToFact(factItem: factItem)
                        }
                }
            }
        }
        .navigationTitle("Liked Facts")
        .searchable(text: $searchText, prompt: "Search liked facts")
        .toolbar {
            if !resolvedFacts.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear All") {
                        showClearConfirmation = true
                    }
                    .foregroundStyle(.red)
                }
            }
        }
        .confirmationDialog("Clear All Likes?", isPresented: $showClearConfirmation, titleVisibility: .visible) {
            Button("Clear All", role: .destructive) {
                appState.clearLikes()
                loadFacts()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will remove all \(resolvedFacts.count) liked facts. This action cannot be undone.")
        }
        .onAppear {
            loadFacts()
        }
        .onChange(of: appState.likedFactIDs) {
            loadFacts()
        }
    }
    
    private func loadFacts() {
        let repo = FactRepository.shared
        var facts: [FactItem] = []
        
        // Convert Set to Array and sort by most recently liked first
        // Use recentFactIDs as a hint for sorting (items in recents appear first)
        let sortedIDs = Array(appState.likedFactIDs).sorted { id1, id2 in
            let index1 = appState.recentFactIDs.firstIndex(of: id1) ?? Int.max
            let index2 = appState.recentFactIDs.firstIndex(of: id2) ?? Int.max
            return index1 < index2
        }
        
        // Resolve each liked fact ID
        for factID in sortedIDs {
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
    
    private func navigateToFact(factItem: FactItem) {
        // Pop to root (Home)
        router.popToRoot()
        
        // Set the fact as current in HomeFeedView's FeedViewModel
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            NotificationCenter.default.post(
                name: NSNotification.Name("SetCurrentFact"),
                object: nil,
                userInfo: ["factID": factItem.id]
            )
        }
    }
}

private struct LikedFactRow: View {
    let factItem: FactItem
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Heart icon
            Image(systemName: "heart.fill")
                .font(.system(size: 16))
                .foregroundStyle(.red)
                .padding(.top, 2)
            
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
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        LikedFactsView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}

