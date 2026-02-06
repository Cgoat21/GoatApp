//
//  FactSequenceManager.swift
//  GoatApp
//
//  Manages fact sequences/learning paths
//

import Foundation
#if canImport(Supabase)
import Supabase
#endif

@MainActor
public final class FactSequenceManager {
    public static let shared = FactSequenceManager()
    
    private var client: SupabaseClient? {
        #if canImport(Supabase)
        return SupabaseClientProvider.shared.client
        #else
        return nil
        #endif
    }
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// Get all public sequences
    public func getSequences(category: String? = nil) async throws -> [FactSequenceRow] {
        return try await FactService.shared.getFactSequences(category: category)
    }
    
    /// Get facts in a sequence (ordered)
    public func getSequenceFacts(sequenceId: UUID) async throws -> [FactRow] {
        return try await FactService.shared.getSequenceFacts(sequenceId: sequenceId)
    }
    
    /// Create a new sequence
    public func createSequence(
        name: String,
        description: String?,
        category: String?,
        isPublic: Bool = true,
        createdBy: UUID? = nil
    ) async throws -> FactSequenceRow {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactSequenceManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let sequence = FactSequenceRow(
            id: UUID(),
            name: name,
            description: description,
            category: category,
            isPublic: isPublic,
            createdBy: createdBy
        )
        
        let response: [FactSequenceRow] = try await client
            .from("fact_sequences")
            .insert(sequence)
            .select()
            .execute()
            .value
        
        return response.first ?? sequence
        #else
        throw NSError(domain: "FactSequenceManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Add a fact to a sequence
    public func addFactToSequence(
        sequenceId: UUID,
        factId: UUID,
        orderIndex: Int
    ) async throws {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactSequenceManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        struct SequenceItem: Codable {
            let sequenceId: UUID
            let factId: UUID
            let orderIndex: Int
            
            enum CodingKeys: String, CodingKey {
                case sequenceId = "sequence_id"
                case factId = "fact_id"
                case orderIndex = "order_index"
            }
        }
        
        let item = SequenceItem(
            sequenceId: sequenceId,
            factId: factId,
            orderIndex: orderIndex
        )
        
        _ = try await client
            .from("fact_sequence_items")
            .insert(item)
            .execute()
        #else
        throw NSError(domain: "FactSequenceManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Remove a fact from a sequence
    public func removeFactFromSequence(
        sequenceId: UUID,
        factId: UUID
    ) async throws {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactSequenceManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        _ = try await client
            .from("fact_sequence_items")
            .delete()
            .eq("sequence_id", value: sequenceId.uuidString)
            .eq("fact_id", value: factId.uuidString)
            .execute()
        #else
        throw NSError(domain: "FactSequenceManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
}

