//
//  SyncEngine.swift
//  GoatApp
//
//  Handles synchronization between local AppState and Supabase cloud storage
//

import Foundation
import Combine

/// Sync status for tracking synchronization state
public enum SyncStatus: Equatable {
    case idle
    case syncing
    case success
    case error(String)
    
    public static func == (lhs: SyncStatus, rhs: SyncStatus) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.syncing, .syncing), (.success, .success):
            return true
        case (.error(let lhsMessage), .error(let rhsMessage)):
            return lhsMessage == rhsMessage
        default:
            return false
        }
    }
}

/// Engine for syncing local AppState with Supabase cloud storage
@MainActor
public final class SyncEngine: ObservableObject {
    public static let shared = SyncEngine()
    
    @Published public var lastSyncDate: Date?
    @Published public var syncStatus: SyncStatus = .idle
    
    private init() {}
    
    // MARK: - Primary Sync Method
    
    /// Syncs local AppState with Supabase cloud storage
    /// - Parameters:
    ///   - appState: The local app state to sync
    ///   - supabase: The Supabase service instance
    public func sync(appState: AppState, supabase: SupabaseService) async {
        // Check if Supabase is configured
        guard supabase.isAvailable else {
            syncStatus = .error("Supabase is not configured")
            return
        }
        
        // Check if user is signed in
        guard let userID = supabase.sessionUserID else {
            // Not signed in, do nothing
            return
        }
        
        syncStatus = .syncing
        
        do {
            // Pull: Fetch data from Supabase
            let profile = try await supabase.fetchProfile(userID: userID)
            let cloudLikes = try await supabase.fetchLikes(userID: userID)
            let cloudUserFacts = try await supabase.fetchUserFacts(userID: userID)
            let cloudCollections = try await supabase.fetchCollections(userID: userID)
            let cloudCollectionItems = try await supabase.fetchCollectionItems(userID: userID)
            
            // Merge: Combine local and cloud data
            let mergedProfile = mergeProfile(local: appState, cloud: profile, userID: userID)
            let mergedLikes = mergeLikes(local: appState.likedFactIDs, cloud: cloudLikes)
            let mergedUserFacts = mergeUserFacts(local: appState.userFacts, cloud: cloudUserFacts, userID: userID)
            let mergedCollections = mergeCollections(local: appState.collections, cloud: cloudCollections, userID: userID)
            let mergedCollectionItems = mergeCollectionItems(
                local: appState.collections,
                cloud: cloudCollectionItems,
                userID: userID
            )
            
            // Update local AppState with merged data
            applyMergedDataToAppState(
                appState: appState,
                profile: mergedProfile,
                likes: mergedLikes,
                userFacts: mergedUserFacts,
                collections: mergedCollections,
                collectionItems: mergedCollectionItems
            )
            
            // Push: Write merged data back to Supabase
            try await supabase.upsertProfile(mergedProfile)
            try await supabase.upsertLikes(userID: userID, factIDs: Array(mergedLikes))
            try await supabase.upsertUserFacts(userID: userID, facts: mergedUserFacts)
            try await supabase.upsertCollections(userID: userID, collections: mergedCollections)
            try await supabase.upsertCollectionItems(userID: userID, items: mergedCollectionItems)
            
            // Update sync status
            lastSyncDate = Date()
            syncStatus = .success
            
        } catch {
            syncStatus = .error(error.localizedDescription)
            print("Sync error: \(error)")
        }
    }
    
    // MARK: - Merge Logic
    
    /// Merges local AppState with cloud profile
    private func mergeProfile(local: AppState, cloud: ProfileRow?, userID: UUID) -> ProfileRow {
        guard let cloud = cloud else {
            // No cloud profile, create from local
            return ProfileRow(
                id: userID, // Use userID as profile id
                selectedWallpaper: local.selectedWallpaper,
                interests: Array(local.selectedInterestTopicIDs),
                fontStyle: local.preferredFontStyle.rawValue,
                textScale: local.textSizeScale,
                hapticsEnabled: local.hapticsEnabled,
                showSources: local.showSourceLabels,
                updatedAt: Date()
            )
        }
        
        // MVP: Prefer local for wallpaper/settings
        // Union merge for interests
        let localInterests = Set(local.selectedInterestTopicIDs)
        let cloudInterests = Set(cloud.interests ?? [])
        let mergedInterests = Array(localInterests.union(cloudInterests))
        
        return ProfileRow(
            id: cloud.id,
            selectedWallpaper: local.selectedWallpaper, // Prefer local
            interests: mergedInterests.isEmpty ? nil : mergedInterests,
            fontStyle: local.preferredFontStyle.rawValue, // Prefer local
            textScale: local.textSizeScale, // Prefer local
            hapticsEnabled: local.hapticsEnabled, // Prefer local
            showSources: local.showSourceLabels, // Prefer local
            updatedAt: Date()
        )
    }
    
    /// Merges local likes with cloud likes (union sets)
    private func mergeLikes(local: Set<String>, cloud: [LikeRow]) -> Set<String> {
        let cloudFactIDs = Set(cloud.map { $0.factId })
        return local.union(cloudFactIDs)
    }
    
    /// Merges local user facts with cloud user facts (union by id)
    private func mergeUserFacts(local: [FactItem], cloud: [UserFactRow], userID: UUID) -> [UserFactRow] {
        var merged: [UserFactRow] = []
        var seenIDs = Set<String>()
        
        // Add cloud facts first
        for cloudFact in cloud {
            merged.append(cloudFact)
            seenIDs.insert(cloudFact.id.uuidString)
        }
        
        // Add local facts that aren't in cloud
        for localFact in local {
            if !seenIDs.contains(localFact.id) {
                // Convert FactItem to UserFactRow
                let userFactRow = UserFactRow(
                    id: UUID(uuidString: localFact.id) ?? UUID(),
                    userId: userID,
                    topicId: localFact.topicID,
                    subtopicId: localFact.subtopicID,
                    text: localFact.text,
                    source: localFact.source,
                    createdAt: localFact.createdAt
                )
                merged.append(userFactRow)
            }
        }
        
        return merged
    }
    
    /// Merges local collections with cloud collections
    private func mergeCollections(local: [FactCollection], cloud: [CollectionRow], userID: UUID) -> [CollectionRow] {
        var merged: [CollectionRow] = []
        var seenIDs = Set<UUID>()
        
        // Add cloud collections first
        for cloudCollection in cloud {
            merged.append(cloudCollection)
            seenIDs.insert(cloudCollection.id)
        }
        
        // Add local collections that aren't in cloud
        // If name differs, prefer local (MVP)
        for localCollection in local {
            if let existingIndex = merged.firstIndex(where: { $0.id == localCollection.id }) {
                // Collection exists in both, prefer local name
                merged[existingIndex] = CollectionRow(
                    id: localCollection.id,
                    userId: merged[existingIndex].userId,
                    name: localCollection.name, // Prefer local
                    createdAt: merged[existingIndex].createdAt
                )
            } else if !seenIDs.contains(localCollection.id) {
                // New local collection
                let collectionRow = CollectionRow(
                    id: localCollection.id,
                    userId: userID,
                    name: localCollection.name,
                    createdAt: localCollection.createdAt
                )
                merged.append(collectionRow)
                seenIDs.insert(localCollection.id)
            }
        }
        
        return merged
    }
    
    /// Merges local collection items with cloud collection items
    private func mergeCollectionItems(local: [FactCollection], cloud: [CollectionItemRow], userID: UUID) -> [CollectionItemRow] {
        var merged: [CollectionItemRow] = []
        var seenPairs = Set<String>() // "collectionID-factID"
        
        // Add cloud items first
        for cloudItem in cloud {
            let key = "\(cloudItem.collectionId.uuidString)-\(cloudItem.factId)"
            merged.append(cloudItem)
            seenPairs.insert(key)
        }
        
        // Add local items that aren't in cloud (union by collectionID + factID)
        for localCollection in local {
            for factID in localCollection.factIDs {
                let key = "\(localCollection.id.uuidString)-\(factID)"
                if !seenPairs.contains(key) {
                    let item = CollectionItemRow(
                        collectionId: localCollection.id,
                        userId: userID,
                        factId: factID,
                        createdAt: Date()
                    )
                    merged.append(item)
                    seenPairs.insert(key)
                }
            }
        }
        
        return merged
    }
    
    // MARK: - Apply Merged Data to AppState
    
    /// Applies merged data back to local AppState
    private func applyMergedDataToAppState(
        appState: AppState,
        profile: ProfileRow,
        likes: Set<String>,
        userFacts: [UserFactRow],
        collections: [CollectionRow],
        collectionItems: [CollectionItemRow]
    ) {
        // Update interests (union merge)
        if let interests = profile.interests, !interests.isEmpty {
            let currentInterests = Set(appState.selectedInterestTopicIDs)
            let mergedInterests = currentInterests.union(Set(interests))
            appState.setInterests(mergedInterests)
        }
        
        // Update likes (union merge)
        for factID in likes {
            if !appState.likedFactIDs.contains(factID) {
                appState.likedFactIDs.insert(factID)
            }
        }
        
        // Update user facts (union by id)
        var existingFactIDs = Set(appState.userFacts.map { $0.id })
        for userFactRow in userFacts {
            if !existingFactIDs.contains(userFactRow.id.uuidString) {
                // Convert UserFactRow to FactItem
                let factItem = FactItem(
                    id: userFactRow.id.uuidString,
                    topicID: userFactRow.topicId,
                    subtopicID: userFactRow.subtopicId,
                    text: userFactRow.text,
                    source: userFactRow.source,
                    isUserCreated: true,
                    createdAt: userFactRow.createdAt ?? Date()
                )
                appState.userFacts.append(factItem)
                existingFactIDs.insert(factItem.id)
            }
        }
        
        // Update collections (merge by id, prefer local name)
        var existingCollectionIDs = Set(appState.collections.map { $0.id })
        for collectionRow in collections {
            if let existingIndex = appState.collections.firstIndex(where: { $0.id == collectionRow.id }) {
                // Update existing collection (keep local name if different)
                if appState.collections[existingIndex].name != collectionRow.name {
                    // Local name takes precedence (already in AppState)
                    continue
                }
            } else {
                // New collection from cloud
                let factCollection = FactCollection(
                    id: collectionRow.id,
                    name: collectionRow.name,
                    factIDs: [], // Will be populated from collectionItems
                    createdAt: collectionRow.createdAt ?? Date()
                )
                appState.collections.append(factCollection)
                existingCollectionIDs.insert(collectionRow.id)
            }
        }
        
        // Update collection items (union by collectionID + factID)
        for item in collectionItems {
            if let collectionIndex = appState.collections.firstIndex(where: { $0.id == item.collectionId }) {
                if !appState.collections[collectionIndex].factIDs.contains(item.factId) {
                    appState.collections[collectionIndex].factIDs.append(item.factId)
                }
            }
        }
    }
}

