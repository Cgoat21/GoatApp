//
//  FactRelationshipManager.swift
//  GoatApp
//
//  Manages related facts and tracks relationship clicks
//

import Foundation
#if canImport(Supabase)
import Supabase
#endif

@MainActor
public final class FactRelationshipManager {
    public static let shared = FactRelationshipManager()
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// Get related facts for a given fact
    public func getRelatedFacts(factId: UUID, limit: Int = 5) async throws -> [FactRow] {
        return try await FactService.shared.getRelatedFacts(factId: factId, limit: limit)
    }
    
    /// Create a relationship between two facts
    public func createRelationship(
        sourceFactId: UUID,
        targetFactId: UUID,
        relationshipType: String = "related",
        strength: Int = 5
    ) async throws -> FactRelationshipRow {
        return try await FactService.shared.createFactRelationship(
            sourceFactId: sourceFactId,
            targetFactId: targetFactId,
            relationshipType: relationshipType,
            strength: strength
        )
    }
    
    /// Track a click on a related fact relationship
    public func trackRelationshipClick(sourceFactId: UUID, targetFactId: UUID) {
        Task {
            // Track the click via engagement tracker
            EngagementTracker.shared.trackRelatedFactClick(factId: sourceFactId)
            
            // Update relationship click count in database
            await updateRelationshipClickCount(sourceFactId: sourceFactId, targetFactId: targetFactId)
        }
    }
    
    /// Suggest related facts based on tags/categories
    public func suggestRelatedFacts(factId: UUID, limit: Int = 5) async throws -> [FactRow] {
        // First try to get explicitly defined relationships
        let explicitRelations = try await getRelatedFacts(factId: factId, limit: limit)
        
        if explicitRelations.count >= limit {
            return explicitRelations
        }
        
        // If not enough, find facts with similar tags/categories
        #if canImport(Supabase)
        guard let client = SupabaseClientProvider.shared.client else {
            return explicitRelations
        }
        
        // Get the current fact to find similar ones
        let currentFactResponse: [FactRow] = try await client
            .from("facts")
            .select()
            .eq("id", value: factId.uuidString)
            .execute()
            .value
        
        guard let currentFact = currentFactResponse.first,
              let category = currentFact.category else {
            return explicitRelations
        }
        
        // Find facts in same category
        let similarFacts: [FactRow] = try await client
            .from("facts")
            .select()
            .eq("category", value: category)
            .neq("id", value: factId.uuidString)
            .eq("is_active", value: true)
            .limit(limit - explicitRelations.count)
            .execute()
            .value
        
        return explicitRelations + similarFacts
        #else
        return explicitRelations
        #endif
    }
    
    // MARK: - Private Methods
    
    private func updateRelationshipClickCount(sourceFactId: UUID, targetFactId: UUID) async {
        #if canImport(Supabase)
        guard let client = SupabaseClientProvider.shared.client else { return }
        
        do {
            // Get current click count
            struct RelationshipClick: Codable {
                let clickCount: Int64
                
                enum CodingKeys: String, CodingKey {
                    case clickCount = "click_count"
                }
            }
            
            let current: [RelationshipClick] = try await client
                .from("fact_relationships")
                .select("click_count")
                .eq("source_fact_id", value: sourceFactId.uuidString)
                .eq("target_fact_id", value: targetFactId.uuidString)
                .execute()
                .value
            
            if let currentCount = current.first {
                // Increment click count
                _ = try await client
                    .from("fact_relationships")
                    .update(["click_count": currentCount.clickCount + 1])
                    .eq("source_fact_id", value: sourceFactId.uuidString)
                    .eq("target_fact_id", value: targetFactId.uuidString)
                    .execute()
            }
        } catch {
            print("❌ Failed to update relationship click count: \(error)")
        }
        #endif
    }
}

