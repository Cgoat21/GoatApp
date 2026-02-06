//
//  EngagementTracker.swift
//  GoatApp
//
//  Tracks engagement metrics for facts and updates trending scores
//

import Foundation
#if canImport(Supabase)
import Supabase
#endif

@MainActor
public final class EngagementTracker {
    public static let shared = EngagementTracker()
    
    private var pendingUpdates: [UUID: EngagementUpdate] = [:]
    private var updateTimer: Timer?
    private let batchUpdateInterval: TimeInterval = 5.0 // Batch updates every 5 seconds
    
    private init() {
        startBatchUpdateTimer()
    }
    
    // MARK: - Public Methods
    
    /// Track a fact view
    public func trackView(factId: UUID) {
        addUpdate(factId: factId) { update in
            update.viewCount += 1
            update.lastEngagedAt = Date()
        }
    }
    
    /// Track a fact like
    public func trackLike(factId: UUID) {
        addUpdate(factId: factId) { update in
            update.likeCount += 1
            update.lastEngagedAt = Date()
        }
    }
    
    /// Track a fact save
    public func trackSave(factId: UUID) {
        addUpdate(factId: factId) { update in
            update.saveCount += 1
            update.lastEngagedAt = Date()
        }
    }
    
    /// Track a fact share
    public func trackShare(factId: UUID) {
        addUpdate(factId: factId) { update in
            update.shareCount += 1
            update.lastEngagedAt = Date()
        }
    }
    
    /// Track time spent viewing a fact
    public func trackTimeSpent(factId: UUID, seconds: Int64) {
        addUpdate(factId: factId) { update in
            update.totalTimeSpentSeconds += seconds
            update.lastEngagedAt = Date()
        }
    }
    
    /// Track a click on a related fact
    public func trackRelatedFactClick(factId: UUID) {
        addUpdate(factId: factId) { update in
            update.relatedFactsClicks += 1
            update.lastEngagedAt = Date()
        }
    }
    
    /// Add a user rating
    public func addRating(factId: UUID, rating: Int) {
        addUpdate(factId: factId) { update in
            update.userRatingsSum += rating
            update.userRatingsCount += 1
            update.lastEngagedAt = Date()
        }
    }
    
    /// Force immediate update (for critical actions)
    public func flushUpdates() async {
        await performBatchUpdate()
    }
    
    // MARK: - Private Methods
    
    private func addUpdate(factId: UUID, updateBlock: (inout EngagementUpdate) -> Void) {
        if pendingUpdates[factId] == nil {
            pendingUpdates[factId] = EngagementUpdate(factId: factId)
        }
        updateBlock(&pendingUpdates[factId]!)
    }
    
    private func startBatchUpdateTimer() {
        updateTimer = Timer.scheduledTimer(withTimeInterval: batchUpdateInterval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                await self?.performBatchUpdate()
            }
        }
    }
    
    private func performBatchUpdate() async {
        guard !pendingUpdates.isEmpty else { return }
        
        let updates = pendingUpdates
        pendingUpdates.removeAll()
        
        #if canImport(Supabase)
        guard let client = SupabaseClientProvider.shared.client else {
            print("⚠️ EngagementTracker: Supabase client not available")
            return
        }
        
        for (factId, update) in updates {
            do {
                // Create engagement row struct
                struct EngagementUpdateRow: Codable {
                    let factId: UUID
                    let viewCount: Int64
                    let likeCount: Int64
                    let saveCount: Int64
                    let shareCount: Int64
                    let totalTimeSpentSeconds: Int64
                    let relatedFactsClicks: Int64
                    let userRatingsSum: Int
                    let userRatingsCount: Int
                    let lastEngagedAt: Date?
                    let updatedAt: Date
                    
                    enum CodingKeys: String, CodingKey {
                        case factId = "fact_id"
                        case viewCount = "view_count"
                        case likeCount = "like_count"
                        case saveCount = "save_count"
                        case shareCount = "share_count"
                        case totalTimeSpentSeconds = "total_time_spent_seconds"
                        case relatedFactsClicks = "related_facts_clicks"
                        case userRatingsSum = "user_ratings_sum"
                        case userRatingsCount = "user_ratings_count"
                        case lastEngagedAt = "last_engaged_at"
                        case updatedAt = "updated_at"
                    }
                }
                
                let engagementRow = EngagementUpdateRow(
                    factId: factId,
                    viewCount: update.viewCount,
                    likeCount: update.likeCount,
                    saveCount: update.saveCount,
                    shareCount: update.shareCount,
                    totalTimeSpentSeconds: update.totalTimeSpentSeconds,
                    relatedFactsClicks: update.relatedFactsClicks,
                    userRatingsSum: update.userRatingsSum,
                    userRatingsCount: update.userRatingsCount,
                    lastEngagedAt: update.lastEngagedAt,
                    updatedAt: Date()
                )
                
                // Use upsert to update or insert engagement record
                _ = try await client
                    .from("fact_engagement")
                    .upsert(engagementRow, onConflict: "fact_id")
                    .execute()
                
                print("✅ EngagementTracker: Updated engagement for fact \(factId.uuidString)")
            } catch {
                print("❌ EngagementTracker: Failed to update engagement for fact \(factId.uuidString): \(error)")
                // Re-add to pending updates for retry
                pendingUpdates[factId] = update
            }
        }
        #else
        print("⚠️ EngagementTracker: Supabase not available, updates queued locally")
        #endif
    }
}

// MARK: - EngagementUpdate

private struct EngagementUpdate {
    var factId: UUID
    var viewCount: Int64 = 0
    var likeCount: Int64 = 0
    var saveCount: Int64 = 0
    var shareCount: Int64 = 0
    var totalTimeSpentSeconds: Int64 = 0
    var relatedFactsClicks: Int64 = 0
    var userRatingsSum: Int = 0
    var userRatingsCount: Int = 0
    var lastEngagedAt: Date?
    
    init(factId: UUID) {
        self.factId = factId
    }
}

