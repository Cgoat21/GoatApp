//
//  SyncBannerView.swift
//  GoatApp
//
//  Non-intrusive banner encouraging Sign in with Apple for cloud sync
//

import SwiftUI
import AuthenticationServices

struct SyncBannerView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var supabase: SupabaseService
    @EnvironmentObject private var syncEngine: SyncEngine
    @StateObject private var appleAuthVM = AppleAuthViewModel()
    
    var body: some View {
        if appState.shouldShowSyncBanner && supabase.sessionUserID == nil {
            HStack(spacing: 8) {
                // Compact icon
                Image(systemName: "icloud.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.blue)
                
                // Compact text
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sync your favorites")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.primary)
                    
                    Text("Sign in to back up")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                
                Spacer(minLength: 8)
                
                // Compact buttons
                HStack(spacing: 6) {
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
                                // Hide banner on successful sign-in
                                if supabase.sessionUserID != nil {
                                    appState.shouldShowSyncBanner = false
                                }
                            }
                        }
                    )
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 28)
                    .cornerRadius(6)
                    .disabled(appleAuthVM.isAuthorizing)
                    
                    Button {
                        appState.dismissSyncBanner()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(width: 36, height: 36)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .animation(.easeInOut(duration: 0.25), value: appState.shouldShowSyncBanner)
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
    }
}

#Preview {
    SyncBannerView()
        .environmentObject(AppState())
        .environmentObject(SupabaseService.shared)
        .environmentObject(SyncEngine.shared)
        .padding()
}

