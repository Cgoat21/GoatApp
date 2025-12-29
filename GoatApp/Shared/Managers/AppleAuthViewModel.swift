//
//  AppleAuthViewModel.swift
//  GoatApp
//
//  Handles Sign in with Apple authentication flow with nonce generation
//

import Foundation
import Combine
import AuthenticationServices
import CryptoKit

/// View model for handling Sign in with Apple authentication
@MainActor
public final class AppleAuthViewModel: NSObject, ObservableObject {
    @Published public var isAuthorizing: Bool = false
    @Published public var authErrorMessage: String? = nil
    
    private var currentNonce: String?
    
    public override init() {
        super.init()
    }
    
    // MARK: - Apple Request Configuration
    
    /// Configures an Apple ID authorization request with nonce
    /// - Parameter request: The ASAuthorizationAppleIDRequest to configure
    public func configureAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        // Generate a random nonce string
        let nonce = randomNonceString()
        currentNonce = nonce
        
        // Set requested scopes
        request.requestedScopes = [.fullName, .email]
        
        // Set nonce (SHA256 hashed for security)
        request.nonce = sha256(nonce)
    }
    
    // MARK: - Apple Completion Handler
    
    /// Handles the completion of Sign in with Apple authorization
    /// - Parameters:
    ///   - result: The authorization result from Apple
    ///   - supabase: The Supabase service instance
    ///   - syncEngine: The sync engine instance
    ///   - appState: The app state instance
    public func handleAppleCompletion(
        result: Result<ASAuthorization, Error>,
        supabase: SupabaseService,
        syncEngine: SyncEngine,
        appState: AppState
    ) async {
        isAuthorizing = true
        authErrorMessage = nil
        
        switch result {
        case .success(let authorization):
            guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                authErrorMessage = "Invalid authorization credential"
                isAuthorizing = false
                return
            }
            
            // Extract identity token
            guard let identityTokenData = appleIDCredential.identityToken,
                  let idTokenString = String(data: identityTokenData, encoding: .utf8) else {
                authErrorMessage = "Failed to extract identity token"
                isAuthorizing = false
                return
            }
            
            // Ensure we have the raw nonce (for verification)
            guard let rawNonce = currentNonce else {
                authErrorMessage = "Nonce not found - request may have been tampered with"
                isAuthorizing = false
                return
            }
            
            // Sign in to Supabase with Apple ID token and nonce
            do {
                try await supabase.signInWithApple(idToken: idTokenString, rawNonce: rawNonce)
                
                // Trigger sync after successful sign-in
                await syncEngine.sync(appState: appState, supabase: supabase)
                
                // Clear nonce after successful authentication
                currentNonce = nil
                
            } catch {
                authErrorMessage = "Sign-in failed: \(error.localizedDescription)"
                print("Supabase sign-in error: \(error)")
            }
            
        case .failure(let error):
            authErrorMessage = "Authorization failed: \(error.localizedDescription)"
            print("Apple authorization error: \(error)")
        }
        
        isAuthorizing = false
    }
    
    // MARK: - Nonce Helpers
    
    /// Generates a random nonce string for security
    /// - Parameter length: The length of the nonce string (default: 32)
    /// - Returns: A random string suitable for use as a nonce
    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        let charset: [Character] =
            Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remainingLength = length
        
        while remainingLength > 0 {
            let randoms: [UInt8] = (0..<16).map { _ in
                var random: UInt8 = 0
                let errorCode = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
                if errorCode != errSecSuccess {
                    fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
                }
                return random
            }
            
            randoms.forEach { random in
                if remainingLength == 0 {
                    return
                }
                
                if random < charset.count {
                    result.append(charset[Int(random)])
                    remainingLength -= 1
                }
            }
        }
        
        return result
    }
    
    /// Computes SHA256 hash of a string and returns it as base64-encoded string
    /// Apple requires the nonce to be SHA256 hashed and base64 encoded
    /// - Parameter input: The string to hash
    /// - Returns: The SHA256 hash as a base64-encoded string
    private func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        let hashBytes = Data(hashedData)
        return hashBytes.base64EncodedString()
    }
}

