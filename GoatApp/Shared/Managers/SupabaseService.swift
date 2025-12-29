//
//  SupabaseService.swift
//  GoatApp
//
//  Handles authentication and CRUD operations for Supabase sync
//

import Foundation
import Combine
import Supabase
import AuthenticationServices

/// Service for managing Supabase authentication and data synchronization
@MainActor
public final class SupabaseService: ObservableObject {
    public static let shared = SupabaseService()
    
    @Published public var sessionUserID: UUID?
    @Published public var isAvailable: Bool = false
    
    private var client: SupabaseClient? {
        SupabaseClientProvider.shared.client
    }
    
    private init() {
        self.isAvailable = SupabaseClientProvider.shared.isConfigured
        if isAvailable {
            Task {
                await restoreSession()
            }
        }
    }
    
    // MARK: - Authentication
    
    /// Restores the current session if one exists
    public func restoreSession() async {
        guard let client = client else {
            sessionUserID = nil
            return
        }
        do {
            let session = try await client.auth.session
            // Supabase user.id is already a UUID
            sessionUserID = session.user.id
        } catch {
            // No active session
            sessionUserID = nil
        }
    }
    
    /// Signs in anonymously or prepares for email sign-in later
    /// This is a placeholder for future implementation
    public func signInAnonymouslyOrEmailLater() async throws {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        // Placeholder: Sign in anonymously
        // For now, we'll create an anonymous session
        // In production, you might want to check if user exists first
        
        do {
            let response = try await client.auth.signInAnonymously()
            // Supabase user.id is already a UUID
            sessionUserID = response.user.id
        } catch {
            // If anonymous sign-in fails, we might want to handle it differently
            throw error
        }
    }
    
    /// Signs in with Apple ID token and raw nonce
    /// - Parameters:
    ///   - idToken: The Apple ID token string
    ///   - rawNonce: The raw nonce used in the authorization request (for verification)
    public func signInWithApple(idToken: String, rawNonce: String) async throws {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        let response = try await client.auth.signInWithIdToken(
            credentials: OpenIDConnectCredentials(
                provider: .apple,
                idToken: idToken,
                nonce: rawNonce
            )
        )
        // Store session user ID from returned session/user
        sessionUserID = response.user.id
    }
    
    /// Handles Sign in with Apple completion (legacy method - use AppleAuthViewModel instead)
    /// - Parameter result: The authorization result from Sign in with Apple
    @available(*, deprecated, message: "Use AppleAuthViewModel.handleAppleCompletion instead")
    public func handleAppleCompletion(result: Result<ASAuthorization, Error>) async {
        switch result {
        case .success(let authorization):
            guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let identityToken = appleIDCredential.identityToken,
                  let idTokenString = String(data: identityToken, encoding: .utf8) else {
                print("Failed to extract Apple ID token")
                return
            }
            
            guard let client = client else {
                print("Supabase is not configured")
                return
            }
            do {
                // Note: This method doesn't use nonce - use AppleAuthViewModel for proper nonce handling
                let response = try await client.auth.signInWithIdToken(
                    credentials: OpenIDConnectCredentials(
                        provider: .apple,
                        idToken: idTokenString
                    )
                )
                sessionUserID = response.user.id
            } catch {
                print("Apple sign-in error: \(error)")
            }
            
        case .failure(let error):
            print("Apple authorization error: \(error)")
        }
    }
    
    /// Signs out the current user
    public func signOut() async throws {
        guard let client = client else {
            sessionUserID = nil
            return
        }
        try await client.auth.signOut()
        sessionUserID = nil
    }
    
    // MARK: - Data Fetch
    
    /// Fetches user profile by user ID
    public func fetchProfile(userID: UUID) async throws -> ProfileRow? {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        let response: [ProfileRow] = try await client
            .from("profiles")
            .select()
            .eq("id", value: userID.uuidString)
            .execute()
            .value
        
        return response.first
    }
    
    /// Fetches all likes for a user
    public func fetchLikes(userID: UUID) async throws -> [LikeRow] {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        let response: [LikeRow] = try await client
            .from("likes")
            .select()
            .eq("user_id", value: userID.uuidString)
            .execute()
            .value
        
        return response
    }
    
    /// Fetches all user-created facts
    public func fetchUserFacts(userID: UUID) async throws -> [UserFactRow] {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        let response: [UserFactRow] = try await client
            .from("user_facts")
            .select()
            .eq("user_id", value: userID.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
        
        return response
    }
    
    /// Fetches all collections for a user
    public func fetchCollections(userID: UUID) async throws -> [CollectionRow] {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        let response: [CollectionRow] = try await client
            .from("collections")
            .select()
            .eq("user_id", value: userID.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
        
        return response
    }
    
    /// Fetches all collection items for a user
    public func fetchCollectionItems(userID: UUID) async throws -> [CollectionItemRow] {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        let response: [CollectionItemRow] = try await client
            .from("collection_items")
            .select()
            .eq("user_id", value: userID.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
        
        return response
    }
    
    // MARK: - Upserts
    
    /// Upserts (insert or update) a user profile
    public func upsertProfile(_ profile: ProfileRow) async throws {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        try await client
            .from("profiles")
            .upsert(profile)
            .execute()
    }
    
    /// Upserts likes for a user (replace set strategy for MVP)
    /// This deletes all existing likes and inserts the new set
    public func upsertLikes(userID: UUID, factIDs: [String]) async throws {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        // First, delete all existing likes for this user
        try await client
            .from("likes")
            .delete()
            .eq("user_id", value: userID.uuidString)
            .execute()
        
        // Then insert the new likes
        let likes = factIDs.map { factID in
            LikeRow(
                userId: userID,
                factId: factID,
                createdAt: Date()
            )
        }
        
        if !likes.isEmpty {
            try await client
                .from("likes")
                .insert(likes)
                .execute()
        }
    }
    
    /// Upserts user-created facts
    public func upsertUserFacts(userID: UUID, facts: [UserFactRow]) async throws {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        // For upsert, we'll use insert with onConflict
        // Note: This assumes the table has a unique constraint on (user_id, id)
        try await client
            .from("user_facts")
            .upsert(facts)
            .execute()
    }
    
    /// Upserts collections for a user
    public func upsertCollections(userID: UUID, collections: [CollectionRow]) async throws {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        try await client
            .from("collections")
            .upsert(collections)
            .execute()
    }
    
    /// Upserts collection items for a user
    public func upsertCollectionItems(userID: UUID, items: [CollectionItemRow]) async throws {
        guard let client = client else {
            throw NSError(domain: "SupabaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        // For collection items, we might want to replace all items for a user
        // This is a simple upsert - adjust if you need different behavior
        try await client
            .from("collection_items")
            .upsert(items)
            .execute()
    }
}

