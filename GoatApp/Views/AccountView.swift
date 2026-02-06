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
        ScrollView {
            VStack(spacing: 16) {
                // Premium Banner
                Button {
                    router.push(.premium)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Unlock all")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text("Access all categories and remove ads")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                    }
                    .padding(16)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .buttonStyle(.plain)
                
                // Streak Card
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("Your streak: \(appState.streakCount) days")
                        .font(.headline)
                    Spacer()
                }
                .padding(16)
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Customize Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Customize the app")
                        .font(.title3)
                        .bold()
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ], spacing: 12) {
                        profileButton(title: "Topics you follow", icon: "square.stack.3d.up") {
                            router.push(.manageInterests)
                        }
                        
                        profileButton(title: "Reminders", icon: "bell.badge") {
                            router.push(.reminders)
                        }
                        
                        profileButton(title: "App icon", icon: "app.badge") {
                            router.push(.appIcon)
                        }
                        
                        profileButton(title: "Watch", icon: "applewatch") {
                            // Placeholder
                        }
                    }
                }
                
                // Your Library Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your library")
                        .font(.title3)
                        .bold()
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ], spacing: 12) {
                        profileButton(title: "Liked Facts", icon: "heart.fill") {
                            router.push(.likedFacts)
                        }
                        
                        profileButton(title: "Recent Facts", icon: "clock.arrow.circlepath") {
                            router.push(.recentQuotes)
                        }
                        
                        profileButton(title: "My Facts", icon: "plus.square.on.square") {
                            router.push(.myFacts)
                        }
                        
                        profileButton(title: "Collections", icon: "rectangle.stack") {
                            router.push(.collections)
                        }
                    }
                }
                
                // Cloud Sync Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Cloud Sync")
                        .font(.title3)
                        .bold()
                    
                    cloudSyncCard
                }
                
                // Developer Section
                #if DEBUG
                VStack(alignment: .leading, spacing: 12) {
                    Text("Developer")
                        .font(.title3)
                        .bold()
                    
                    developerCard
                }
                #endif
                
                Spacer(minLength: 32)
            }
            .padding(16)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Account")
                    .font(.headline)
            }
            
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    router.pop()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 36, height: 36)
                        .background(Color.white)
                        .clipShape(Circle())
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    router.push(.settings)
                } label: {
                    Image(systemName: "gearshape")
                }
            }
        }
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
    
    // MARK: - Profile Button
    
    private func profileButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: {
            print("\(title) tapped")
            action()
        }) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.blue)
                Text(title)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Cloud Sync Card
    
    private var cloudSyncCard: some View {
        VStack(spacing: 16) {
            if !supabase.isAvailable {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("Supabase not configured")
                            .font(.headline)
                    }
                    
                    Text("Cloud sync is unavailable. Add SUPABASE_URL and SUPABASE_ANON_KEY to Info.plist to enable sync.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else if supabase.sessionUserID == nil {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Sign in with Apple to sync across devices")
                        .font(.subheadline)
                    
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
                    .signInWithAppleButtonStyle(.white)
                    .frame(height: 50)
                    .cornerRadius(12)
                    .disabled(appleAuthVM.isAuthorizing)
                }
            } else {
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Connected")
                            .font(.headline)
                        Spacer()
                    }
                    
                    if let userID = supabase.sessionUserID {
                        HStack {
                            Text("User ID:")
                                .font(.caption)
                            Spacer()
                            Text(userID.uuidString.prefix(8))
                                .font(.caption)
                                .fontDesign(.monospaced)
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
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(syncEngine.syncStatus == .syncing)
                    
                    if let lastSync = syncEngine.lastSyncDate {
                        HStack {
                            Text("Last synced:")
                                .font(.caption)
                            Spacer()
                            Text(lastSync, style: .relative)
                                .font(.caption)
                        }
                    }
                    
                    HStack {
                        Text("Status:")
                            .font(.caption)
                        Spacer()
                        syncStatusView
                    }
                }
            }
        }
        .padding(20)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Developer Card
    
    #if DEBUG
    private var developerCard: some View {
        VStack(spacing: 16) {
            Button {
                FactManager.shared.loadFacts()
                NotificationCenter.default.post(name: .reloadFacts, object: nil)
            } label: {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Reload Facts")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            Button {
                showResetConfirmation = true
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Reset App Data")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.red.opacity(0.2))
                .foregroundColor(.red)
                .cornerRadius(12)
            }
        }
        .padding(20)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    #endif
    
    @ViewBuilder
    private var syncStatusView: some View {
        switch syncEngine.syncStatus {
        case .idle:
            Text("Idle")
                .font(.caption)
        case .syncing:
            HStack(spacing: 4) {
                ProgressView()
                    .scaleEffect(0.7)
                Text("Syncing...")
                    .font(.caption)
            }
        case .success:
            Text("Success")
                .foregroundColor(.green)
                .font(.caption)
        case .error(let message):
            Text("Error: \(message)")
                .foregroundColor(.red)
                .font(.caption)
        }
    }
    
    // MARK: - Debug Reset
    
    private func resetAppData() {
        LocalPersistence.resetAll()
        
        appState.hasCompletedOnboarding = false
        appState.selectedInterestTopicIDs = []
        appState.selectedWallpaper = "wallpaper_abstract_blue"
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
        
        appState.persistToDisk()
    }
}

