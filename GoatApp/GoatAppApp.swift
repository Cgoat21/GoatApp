//
//  GoatAppApp.swift
//  GoatApp
//
//  Main app entry point
//

import SwiftUI
import WidgetKit

@main
@MainActor
struct GoatAppApp: App {
    @StateObject private var factManager = FactManager.shared
    @StateObject private var settingsStore = SettingsStore()
    @StateObject private var router = Router()
    @StateObject private var appState = AppState()
    
    // Use shared singleton instances for Supabase services
    private let supabaseService = SupabaseService.shared
    private let syncEngine = SyncEngine.shared

    init() {
        // Configure RevenueCat before any views render (prevents "Purchases has not been configured" popup)
        SubscriptionManager.shared.configure(appState: nil)
    }
    
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(router)
                .environmentObject(appState)
                .environmentObject(factManager)
                .environmentObject(settingsStore)
                .environmentObject(supabaseService)
                .environmentObject(syncEngine)
                .tint(AppTheme.accent)
                .onOpenURL { url in
                    handleDeepLink(url, router: router, appState: appState)
                }
                .onAppear {
                    // Attach AppState to SubscriptionManager (RevenueCat already configured in init)
                    SubscriptionManager.shared.setAppState(appState)

                    // Initial app setup
                    BatteryMonitor.enableMonitoring()
                    _ = BatteryMonitor.getBatteryLevel()
                    
                    // Verify Supabase connection
                    let supabaseConfigured = SupabaseClientProvider.shared.isConfigured
                    print("🔍 GoatAppApp: Supabase configured: \(supabaseConfigured)")
                    if supabaseConfigured {
                        print("   Client available: \(SupabaseClientProvider.shared.client != nil)")
                    }
                    
                    // Load facts first
                    factManager.loadFacts()
                    
                    // Load categories
                    Task {
                        print("📡 GoatAppApp: Starting category load...")
                        await DynamicCategoryManager.shared.loadCategories()
                        print("📡 GoatAppApp: Category load completed")
                    }
                    
                    // Sync likes after facts are loaded
                    NotificationCenter.default.addObserver(
                        forName: .factsLoaded,
                        object: nil,
                        queue: .main
                    ) { _ in
                        appState.syncLikesToFactManager()
                    }
                }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task { @MainActor in
                    await SubscriptionManager.shared.checkSubscriptionStatus()
                    appState.enforceNonPremiumWallpaper()
                }
            }
        }
    }
    
    // MARK: - Deep Link Handling
    
    private func handleDeepLink(_ url: URL, router: Router, appState: AppState) {
        guard url.scheme == "goatapp" else { return }
        
        // Filter out empty components to avoid off-by-one errors (e.g., leading slash)
        let path = url.pathComponents.filter { !$0.isEmpty && $0 != "/" }
        guard path.count >= 2 else {
            // Just goatapp:// - go to home
            router.path.removeAll()
            return
        }
        
        let action = path[1].lowercased() // like, share, fact, activate
        
        switch action {
        case "activate":
            router.path.removeAll()
            router.push(.appearance)
            return
        case "like":
            if path.count >= 3 {
                appState.toggleLike(factID: path[2])
                router.path.removeAll()
                router.push(.home)
            }
            return
        case "save":
            if path.count >= 3 {
                let factID = path[2]
                router.path.removeAll()
                router.push(.home)
                // Save fact to default collection or show collection picker
                NotificationCenter.default.post(
                    name: .requestSaveFact,
                    object: nil,
                    userInfo: ["factID": factID]
                )
            }
            return
        case "share":
            if path.count >= 3 {
                let factID = path[2]
                router.path.removeAll()
                router.push(.home)
                NotificationCenter.default.post(
                    name: .requestShareFact,
                    object: nil,
                    userInfo: ["id": factID]
                )
            }
            return
        case "fact":
            if path.count >= 3 {
                let factID = path[2]
                router.path.removeAll()
                // Navigate to fact detail view
                router.push(.home)
                NotificationCenter.default.post(
                    name: .requestShowFact,
                    object: nil,
                    userInfo: ["factID": factID]
                )
            }
            return
        case "widget":
            // Widget deep links (if needed in future)
            return
        default:
            router.path.removeAll()
            router.push(.home)
            return
        }
    }
}

