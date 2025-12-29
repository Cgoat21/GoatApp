import SwiftUI
import AuthenticationServices

struct AccountView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var supabase: SupabaseService
    @EnvironmentObject private var syncEngine: SyncEngine
    @StateObject private var appleAuthVM = AppleAuthViewModel()
    @State private var showResetConfirmation = false

    var body: some View {
        List {
            Section("Profile") {
                HStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading) {
                        Text("Guest User").font(.headline)
                        Text("No account linked").foregroundStyle(.secondary)
                    }
                }
            }
            
            Section("Cloud Sync") {
                if !supabase.isAvailable {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                            Text("Supabase not configured")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Text("Cloud sync is unavailable. Add SUPABASE_URL and SUPABASE_ANON_KEY to Info.plist to enable sync.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else if supabase.sessionUserID == nil {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Sign in with Apple to sync across devices")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        SignInWithAppleButton(
                            onRequest: { request in
                                appleAuthVM.configureAppleRequest(request)
                            },
                            onCompletion: { result in
                                Task {
                                    await appleAuthVM.handleAppleCompletion(
                                        result: result,
                                        supabase: supabase,
                                        syncEngine: syncEngine,
                                        appState: appState
                                    )
                                }
                            }
                        )
                        .signInWithAppleButtonStyle(.black)
                        .frame(height: 50)
                        .cornerRadius(8)
                        .disabled(appleAuthVM.isAuthorizing)
                    }
                } else {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Connected")
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    
                    if let userID = supabase.sessionUserID {
                        HStack {
                            Text("User ID:")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(userID.uuidString.prefix(8))
                                .foregroundStyle(.secondary)
                                .font(.caption)
                                .monospaced()
                        }
                    }
                    
                    Button {
                        Task {
                            await syncEngine.sync(appState: appState, supabase: supabase)
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Sync now")
                        }
                    }
                    .disabled(syncEngine.syncStatus == .syncing)
                    
                    if let lastSync = syncEngine.lastSyncDate {
                        HStack {
                            Text("Last synced:")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(lastSync, style: .relative)
                                .foregroundStyle(.secondary)
                                .font(.caption)
                        }
                    }
                    
                    // Show sync status
                    HStack {
                        Text("Status:")
                            .foregroundStyle(.secondary)
                        Spacer()
                        syncStatusView
                    }
                }
            }
            
            Section("Settings") {
                Toggle("Notifications", isOn: .constant(false))
                Button("Manage Interests") {
                    router.push(.manageInterests)
                }
                Button("Restore Purchases") {}
            }
            Section("About") {
                Text("Premium: \(appState.isPremium ? "Enabled" : "Not Active")")
            }
            
            Section("Developer") {
                Button {
                    FactRepository.shared.reloadFromBundle()
                    // Trigger feed refresh by updating a flag or calling refresh
                    // The feed will refresh on next interaction or we can use NotificationCenter
                    NotificationCenter.default.post(name: NSNotification.Name("ReloadFacts"), object: nil)
                } label: {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Reload Facts")
                    }
                }
                
                Button(role: .destructive) {
                    showResetConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("Reset App Data")
                    }
                }
            }
        }
        .navigationTitle("Account")
        .confirmationDialog("Reset App Data?", isPresented: $showResetConfirmation, titleVisibility: .visible) {
            Button("Reset", role: .destructive) {
                resetAppData()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will delete all your saved data including likes, collections, user facts, and preferences. This action cannot be undone.")
        }
        .alert("Sign In Error", isPresented: Binding(
            get: { appleAuthVM.authErrorMessage != nil },
            set: { if !$0 { appleAuthVM.authErrorMessage = nil } }
        )) {
            Button("OK") {
                appleAuthVM.authErrorMessage = nil
            }
        } message: {
            if let errorMessage = appleAuthVM.authErrorMessage {
                Text(errorMessage)
            }
        }
    }
    
    @ViewBuilder
    private var syncStatusView: some View {
        switch syncEngine.syncStatus {
        case .idle:
            Text("Idle")
                .foregroundStyle(.secondary)
                .font(.caption)
        case .syncing:
            HStack(spacing: 4) {
                ProgressView()
                    .scaleEffect(0.7)
                Text("Syncing...")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }
        case .success:
            Text("Success")
                .foregroundStyle(.green)
                .font(.caption)
        case .error(let message):
            Text("Error: \(message)")
                .foregroundStyle(.red)
                .font(.caption)
        }
    }
    
    // MARK: - Debug Reset
    
    /// Resets all app data to defaults
    private func resetAppData() {
        // Clear all persisted data from UserDefaults
        LocalPersistence.resetAll()
        
        // Reset AppState fields to defaults
        appState.hasCompletedOnboarding = false
        appState.selectedInterestTopicIDs = []
        appState.selectedWallpaper = "wallpaper_default"
        appState.selectedAppIconName = nil
        appState.selectedTopicID = nil
        appState.selectedSubtopicID = nil
        appState.likedFactIDs = []
        appState.recentFactIDs = []
        appState.collections = []
        appState.userFacts = []
        appState.preferredFontStyle = .default
        appState.textSizeScale = 1.0
        appState.hapticsEnabled = true
        appState.showSourceLabels = true
        appState.swipeTransitionStyle = .slide
        appState.shouldShowSyncBanner = false
        appState.hasDismissedSyncBanner = false
        appState.hasTriggeredSyncBanner = false
        
        // Persist the reset state to ensure consistency
        appState.persistToDisk()
    }
}
