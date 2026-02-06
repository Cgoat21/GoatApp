import SwiftUI
import StoreKit
import AuthenticationServices
import RevenueCatUI
#if canImport(UIKit)
import UIKit
#endif

struct SettingsView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var supabase: SupabaseService
    @EnvironmentObject private var syncEngine: SyncEngine
    
    @StateObject private var appleAuthVM = AppleAuthViewModel()
    @State private var showCustomerCenter = false
    @State private var showComingSoonAlert = false
    @State private var comingSoonMessage = ""
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            // Background (doesn't block taps)
            AppBackground()
            
            // Content
            ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                // PREMIUM Section
                Spacer()
                    .frame(height: 10)
                settingsSection(title: "PREMIUM") {
                    settingsButton(
                        icon: "creditcard.fill",
                        title: "Manage subscription",
                        action: {
                            showCustomerCenter = true
                        }
                    )
                }
                
                // MAKE IT YOURS Section
                settingsSection(title: "MAKE IT YOURS") {
                    settingsButton(
                        icon: "slider.horizontal.3",
                        title: "Content preferences",
                        action: {
                            router.push(.manageInterests)
                        }
                    )
                }
                
                // ACCOUNT Section
                settingsSection(title: "ACCOUNT") {
                    if supabase.sessionUserID == nil {
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "person.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25))
                                Text("Sign in")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25))
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.white)
                            )
                            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
                            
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
                        settingsButton(
                            icon: "checkmark.circle.fill",
                            title: "Signed in",
                            action: {
                                // Already signed in
                            }
                        )
                    }
                }
                
                // SUPPORT US Section
                settingsSection(title: "SUPPORT US") {
                    settingsButton(
                        icon: "star.fill",
                        title: "Leave us a review",
                        action: {
                            requestReview()
                        }
                    )
                }
                
                // HELP Section
                settingsSection(title: "HELP") {
                    settingsButton(
                        icon: "questionmark.circle.fill",
                        title: "Help",
                        action: {
                            router.push(.help)
                        }
                    )
                }
                
                // FOLLOW US Section
                settingsSection(title: "FOLLOW US") {
                    settingsButton(
                        icon: "camera.fill",
                        title: "Instagram",
                        action: {
                            openInstagram()
                        }
                    )
                    
                    settingsButton(
                        icon: "music.note",
                        title: "TikTok",
                        action: {
                            openTikTok()
                        }
                    )
                }
                
                // OTHER Section
                settingsSection(title: "OTHER") {
                    settingsButton(
                        icon: "lock.shield.fill",
                        title: "Privacy Policy",
                        action: {
                            openLegalURL(LegalURLs.privacyPolicy)
                        }
                    )
                    
                    settingsButton(
                        icon: "doc.text.fill",
                        title: "Terms and Conditions",
                        action: {
                            openLegalURL(LegalURLs.termsAndConditions)
                        }
                    )
                }
                
                // DEV ONLY Section - Remove before publishing!
                #if DEBUG
                settingsSection(title: "DEV ONLY") {
                    devToggleButton(
                        icon: "crown.fill",
                        title: "Premium Access",
                        isOn: appState.isPremium,
                        action: {
                            appState.isPremium.toggle()
                        }
                    )
                }
                #endif
                
                Spacer(minLength: 24)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Settings")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
        .alert("Coming soon", isPresented: $showComingSoonAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(comingSoonMessage)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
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
        .sheet(isPresented: $showCustomerCenter) {
            CustomerCenterView()
        }
    }
    
    // MARK: - Helper Views
    
    private func settingsSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppTheme.colors.textPrimary)
                .textCase(.uppercase)
                .tracking(0.5)
            
            VStack(spacing: 8) {
                content()
            }
        }
    }
    
    private func settingsButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25))
                    .frame(width: 24, height: 24)
                
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25))
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25).opacity(0.6))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Dev Only Toggle Button
    
    /// DEV ONLY: Toggle button for premium access - Remove before publishing!
    private func devToggleButton(icon: String, title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(isOn ? Color.orange : Color(red: 0.18, green: 0.28, blue: 0.25))
                .frame(width: 24, height: 24)
            
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25))
            
            Spacer()
            
            // Toggle switch
            Toggle("", isOn: Binding(
                get: { isOn },
                set: { _ in action() }
            ))
            .labelsHidden()
            .tint(isOn ? Color.orange : Color.gray)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
    
    // MARK: - Actions
    
    private func requestReview() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            AppStore.requestReview(in: scene)
        }
    }
    
    private func openInstagram() {
        // Update with actual Instagram username
        if let url = URL(string: "https://www.instagram.com/goatapp/") {
            UIApplication.shared.open(url)
        }
    }
    
    private func openTikTok() {
        // Update with actual TikTok username
        if let url = URL(string: "https://www.tiktok.com/@goatapp") {
            UIApplication.shared.open(url)
        }
    }

    /// Opens a legal document URL in Safari. Shows "Link not available" alert if URL is nil or invalid.
    private func openLegalURL(_ url: URL?) {
        guard let url = url else {
            errorMessage = "Link not available"
            showError = true
            return
        }
        UIApplication.shared.open(url)
    }
}
