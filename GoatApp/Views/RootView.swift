import SwiftUI

struct RootView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var supabase: SupabaseService
    @EnvironmentObject private var syncEngine: SyncEngine
    @EnvironmentObject private var settingsStore: SettingsStore

    var body: some View {
        if appState.hasCompletedOnboarding {
            mainAppView
        } else {
            OnboardingFunnelView()
        }
    }
    
    private var mainAppView: some View {
        NavigationStack(path: $router.path) {
            HomeFeedView()
                .onAppear { appState.enforceNonPremiumWallpaper() }
                .environmentObject(supabase)
                .environmentObject(syncEngine)
                .toolbar(.hidden, for: .navigationBar)
                .sheet(isPresented: $router.showPremiumSheet) {
                    PaywallView()
                        .environmentObject(appState)
                        .environmentObject(router)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                }
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .home:
                        HomeFeedView()
                            .environmentObject(router)
                            .environmentObject(appState)
                            .environmentObject(supabase)
                            .environmentObject(syncEngine)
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
                        ProfileViewNew()
                            .environmentObject(appState)
                            .environmentObject(router)
                            .environmentObject(supabase)
                            .environmentObject(syncEngine)
                    case .profile:
                        ProfileView()
                            .environmentObject(appState)
                            .environmentObject(router)
                    case .settings:
                        SettingsView()
                            .environmentObject(appState)
                            .environmentObject(router)
                            .environmentObject(supabase)
                            .environmentObject(syncEngine)
                    case .premium:
                        // Premium is now shown as a sheet, not in navigation
                        EmptyView()
                    case .manageInterests:
                        ManageInterestsView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .reminders:
                        RemindersView()
                            .environmentObject(router)
                            .environmentObject(appState)
                            .environmentObject(settingsStore)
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
                            .environmentObject(supabase)
                    case let .collectionDetail(id):
                        CollectionDetailView(collectionID: id)
                            .environmentObject(router)
                            .environmentObject(appState)
                            .environmentObject(supabase)
                    case .recentQuotes:
                        RecentQuotesView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .customize:
                        EditView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .edit:
                        EditView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .appIcon:
                        AppIconPickerView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .searchTopics:
                        SearchTopicsView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .appearance:
                        AppearanceView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .visualTopics:
                        VisualTopicsView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .categories:
                        CategoriesView()
                            .environmentObject(router)
                    case .exploreTopicsNew:
                        ExploreTopicsView()
                            .environmentObject(router)
                    case .widgets:
                        WidgetsView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .categoryManagement:
                        CategoryManagementView()
                            .environmentObject(router)
                    case .bulkImport:
                        BulkImportView()
                            .environmentObject(router)
                    case .factVerification:
                        FactVerificationView()
                            .environmentObject(router)
                    case let .categoryPreview(categoryID, categoryName):
                        CategoryPreviewView(categoryID: categoryID, categoryName: categoryName)
                            .environmentObject(router)
                            .environmentObject(appState)
                            .environmentObject(settingsStore)
                            .environmentObject(supabase)
                            .environmentObject(syncEngine)
                    case let .categorySectionList(sectionTitle, sectionType):
                        CategorySectionListView(sectionTitle: sectionTitle, sectionType: sectionType)
                            .environmentObject(router)
                            .environmentObject(appState)
                    case .help:
                        HelpView()
                            .environmentObject(router)
                    case .streakCalendar:
                        StreakCalendarView()
                            .environmentObject(router)
                            .environmentObject(appState)
                    @unknown default:
                        // Fallback for any future Route cases not yet handled
                        Text("Unsupported route")
                            .font(.headline)
                            .foregroundStyle(.secondary)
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

