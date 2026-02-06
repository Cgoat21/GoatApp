//
//  FactSubmissionManager.swift
//  GoatApp
//
//  Handles user fact submissions and moderation workflow
//

import Foundation
#if canImport(Supabase)
import Supabase
#endif

@MainActor
public final class FactSubmissionManager {
    public static let shared = FactSubmissionManager()
    
    private var client: SupabaseClient? {
        #if canImport(Supabase)
        return SupabaseClientProvider.shared.client
        #else
        return nil
        #endif
    }
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// Submit a fact for review
    public func submitFact(
        text: String,
        category: String?,
        subcategory: String?,
        tags: [String]?,
        sourceUrl: String?,
        submittedBy: UUID?
    ) async throws -> FactSubmissionRow {
        return try await FactService.shared.submitFact(
            text: text,
            category: category,
            subcategory: subcategory,
            tags: tags,
            sourceUrl: sourceUrl,
            submittedBy: submittedBy
        )
    }
    
    /// Get pending submissions
    public func getPendingSubmissions() async throws -> [FactSubmissionRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactSubmissionManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let response: [FactSubmissionRow] = try await client
            .from("fact_submissions")
            .select()
            .eq("submission_status", value: "pending")
            .order("created_at", ascending: false)
            .execute()
            .value
        
        return response
        #else
        throw NSError(domain: "FactSubmissionManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Approve a submission and convert it to a fact
    public func approveSubmission(
        submissionId: UUID,
        reviewedBy: UUID
    ) async throws -> FactRow {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactSubmissionManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        // Get the submission
        let submissions: [FactSubmissionRow] = try await client
            .from("fact_submissions")
            .select()
            .eq("id", value: submissionId.uuidString)
            .execute()
            .value
        
        guard let submission = submissions.first else {
            throw NSError(domain: "FactSubmissionManager", code: -2, userInfo: [NSLocalizedDescriptionKey: "Submission not found"])
        }
        
        // Create fact from submission using a Codable struct
        struct FactInsert: Codable {
            let text: String
            let category: String
            let subcategory: String?
            let tags: [String]?
            let source: String?
            let isActive: Bool
            let reviewStatus: String
            
            enum CodingKeys: String, CodingKey {
                case text
                case category
                case subcategory
                case tags
                case source
                case isActive = "is_active"
                case reviewStatus = "review_status"
            }
        }
        
        let factInsert = FactInsert(
            text: submission.text,
            category: submission.category ?? "General",
            subcategory: submission.subcategory,
            tags: submission.tags,
            source: submission.sourceUrl,
            isActive: true,
            reviewStatus: "approved"
        )
        
        let factResponse: [FactRow] = try await client
            .from("facts")
            .insert(factInsert)
            .select()
            .execute()
            .value
        
        guard let fact = factResponse.first else {
            throw NSError(domain: "FactSubmissionManager", code: -3, userInfo: [NSLocalizedDescriptionKey: "Failed to create fact"])
        }
        
        // Update submission status
        struct SubmissionUpdate: Codable {
            let submissionStatus: String
            let reviewedBy: String
            let reviewedAt: String
            
            enum CodingKeys: String, CodingKey {
                case submissionStatus = "submission_status"
                case reviewedBy = "reviewed_by"
                case reviewedAt = "reviewed_at"
            }
        }
        
        let update = SubmissionUpdate(
            submissionStatus: "approved",
            reviewedBy: reviewedBy.uuidString,
            reviewedAt: ISO8601DateFormatter().string(from: Date())
        )
        
        _ = try await client
            .from("fact_submissions")
            .update(update)
            .eq("id", value: submissionId.uuidString)
            .execute()
        
        return fact
        #else
        throw NSError(domain: "FactSubmissionManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Reject a submission
    public func rejectSubmission(
        submissionId: UUID,
        rejectionReason: String,
        reviewedBy: UUID
    ) async throws {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactSubmissionManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        struct RejectionUpdate: Codable {
            let submissionStatus: String
            let rejectionReason: String
            let reviewedBy: String
            let reviewedAt: String
            
            enum CodingKeys: String, CodingKey {
                case submissionStatus = "submission_status"
                case rejectionReason = "rejection_reason"
                case reviewedBy = "reviewed_by"
                case reviewedAt = "reviewed_at"
            }
        }
        
        let update = RejectionUpdate(
            submissionStatus: "rejected",
            rejectionReason: rejectionReason,
            reviewedBy: reviewedBy.uuidString,
            reviewedAt: ISO8601DateFormatter().string(from: Date())
        )
        
        _ = try await client
            .from("fact_submissions")
            .update(update)
            .eq("id", value: submissionId.uuidString)
            .execute()
        #else
        throw NSError(domain: "FactSubmissionManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
}

