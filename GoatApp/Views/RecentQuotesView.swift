import SwiftUI

struct RecentQuotesView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @StateObject private var factManager = FactManager.shared
    @State private var resolvedFacts: [FactItem] = []
    
    var body: some View {
        List {
            if resolvedFacts.isEmpty {
                Section {
                    Text("No recent quotes yet")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 20)
                }
            } else {
                ForEach(resolvedFacts) { factItem in
                    RecentQuoteRow(factItem: factItem)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                appState.removeRecent(factID: factItem.id)
                                loadFacts()
                            } label: {
                                Label("Remove", systemImage: "trash")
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
                        }
                        .onTapGesture {
                            // Navigate to Home and set this fact as current
                            navigateToFact(factID: factItem.id)
                        }
                }
            }
        }
        .navigationTitle("Recent")
        .onAppear {
            loadFacts()
        }
        .onChange(of: appState.recentFactIDs) {
            loadFacts()
        }
    }
    
    private func loadFacts() {
        let repo = FactRepository.shared
        var facts: [FactItem] = []
        
        // Resolve each recent fact ID
        for factID in appState.recentFactIDs {
            if let factItem = repo.fact(by: factID, from: factManager.facts, appState: appState) {
                facts.append(factItem)
            }
        }
        
        resolvedFacts = facts
    }
    
    private func navigateToFact(factID: String) {
        // Pop to root (Home)
        router.popToRoot()
        
        // Set the fact as current in HomeFeedView's FeedViewModel
        // We need to access the FeedViewModel from HomeFeedView
        // Since we can't directly access it, we'll use a notification or
        // set a flag in appState that HomeFeedView can observe
        
        // For MVP, we'll use a simpler approach: set a selected fact ID in appState
        // and have HomeFeedView observe it
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Post notification or use appState to signal HomeFeedView
            NotificationCenter.default.post(
                name: NSNotification.Name("SetCurrentFact"),
                object: nil,
                userInfo: ["factID": factID]
            )
        }
    }
}

private struct RecentQuoteRow: View {
    let factItem: FactItem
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
        RecentQuotesView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}

