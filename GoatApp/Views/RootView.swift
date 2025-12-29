import SwiftUI

struct RootView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var supabase: SupabaseService
    @EnvironmentObject private var syncEngine: SyncEngine

    var body: some View {
        if appState.hasCompletedOnboarding {
            mainAppView
        } else {
            OnboardingInterestsView()
        }
    }
    
    private var mainAppView: some View {
        NavigationStack(path: $router.path) {
            HomeFeedView()
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .home:
                        HomeFeedView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .generalExplore:
                        GeneralExploreView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case let .topicFeed(topicID, subtopicID):
                        TopicFeedPlaceholderView(topicID: topicID, subtopicID: subtopicID)
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .themes:
                        ThemesView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .account:
                        AccountView()
                            .environmentObject(appState)
                            .environmentObject(router)
                            .environmentObject(supabase)
                            .environmentObject(syncEngine)
                    case .profile:
                        AccountView()
                            .environmentObject(appState)
                            .environmentObject(router)
                            .environmentObject(supabase)
                            .environmentObject(syncEngine)
                    case .settings:
                        AccountView() // Reuse AccountView for settings for now
                            .environmentObject(appState)
                    case .premium:
                        PremiumView()
                            .environmentObject(appState)
                    case .manageInterests:
                        ManageInterestsView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .reminders:
                        RemindersView()
                            .environmentObject(router)
                    case .widgetsHomeInfo:
                        WidgetsHomeInfoView()
                            .environmentObject(router)
                    case .widgetsLockInfo:
                        WidgetsLockInfoView()
                            .environmentObject(router)
                    case .likedFacts:
                        LikedFactsView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .myFacts:
                        MyFactsView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .addMyFact:
                        FactEditorView(factID: nil)
                            .environmentObject(router)
                            .environmentObject(appState)
                    case let .editMyFact(id):
                        FactEditorView(factID: id)
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .collections:
                        CollectionsView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case let .collectionDetail(id):
                        CollectionDetailView(collectionID: id)
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .recentQuotes:
                        RecentQuotesView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .customize:
                        CustomizeView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .appIcon:
                        AppIconPickerView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    }
                }
        }
    }
}

private struct TopicExplorePlaceholder: View {
    let topicID: String
    let subtopicID: String?
    var body: some View {
        VStack(spacing: 8) {
            Text("Topic Feed")
                .font(.title.bold())
            Text("topicID: \(topicID)")
            if let sub = subtopicID { Text("subtopicID: \(sub)") }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

#Preview {
    RootView()
        .environmentObject(Router())
        .environmentObject(AppState())
}
