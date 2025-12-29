//
//  GoatAppApp.swift
//  GoatApp
//
//  Main app entry point
//

import SwiftUI

@main
struct GoatAppApp: App {
    @StateObject private var factManager = FactManager.shared
    @StateObject private var settingsManager = SettingsManager.shared
    @StateObject private var router = Router()
    @StateObject private var appState = AppState()
    
    // Use shared singleton instances for Supabase services
    private let supabaseService = SupabaseService.shared
    private let syncEngine = SyncEngine.shared
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(router)
                .environmentObject(appState)
                .environmentObject(factManager)
                .environmentObject(settingsManager)
                .environmentObject(supabaseService)
                .environmentObject(syncEngine)
                .onAppear {
                    factManager.loadFacts()
                    settingsManager.loadSettings()
                    BatteryMonitor.enableMonitoring()
                    _ = BatteryMonitor.getBatteryLevel()
                }
        }
    }
}
