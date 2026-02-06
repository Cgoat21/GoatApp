//
//  SupabaseDTOs.swift
//  GoatApp
//
//  Data Transfer Objects for Supabase database tables
//  Used for syncing app state with cloud database
//

import Foundation

// MARK: - ProfileRow
/// User profile settings stored in Supabase
public struct ProfileRow: Codable, Identifiable {
    public let id: UUID
    public var selectedWallpaper: String?
    public var interests: [String]? // topic IDs
    public var fontStyle: String?
    public var textScale: Double?
    public var hapticsEnabled: Bool?
    public var showSources: Bool?
    public var updatedAt: Date?
    
    public init(id: UUID, selectedWallpaper: String?, interests: [String]?, fontStyle: String?, textScale: Double?, hapticsEnabled: Bool?, showSources: Bool?, updatedAt: Date?) {
        self.id = id
        self.selectedWallpaper = selectedWallpaper
        self.interests = interests
        self.fontStyle = fontStyle
        self.textScale = textScale
        self.hapticsEnabled = hapticsEnabled
        self.showSources = showSources
        self.updatedAt = updatedAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case selectedWallpaper = "selected_wallpaper"
        case interests
        case fontStyle = "font_style"
        case textScale = "text_scale"
        case hapticsEnabled = "haptics_enabled"
        case showSources = "show_sources"
        case updatedAt = "updated_at"
    }
}

// MARK: - LikeRow
/// User likes/favorites for facts
public struct LikeRow: Codable {
    public let userId: UUID
    public let factId: String
    public let createdAt: Date?
    
    public init(userId: UUID, factId: String, createdAt: Date?) {
        self.userId = userId
        self.factId = factId
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case factId = "fact_id"
        case createdAt = "created_at"
    }
}

// MARK: - UserFactRow
/// User-created facts
public struct UserFactRow: Codable, Identifiable {
    public let id: UUID
    public let userId: UUID
    public let topicId: String
    public let subtopicId: String?
    public let text: String
    public let source: String?
    public let createdAt: Date?
    
    public init(id: UUID, userId: UUID, topicId: String, subtopicId: String?, text: String, source: String?, createdAt: Date?) {
        self.id = id
        self.userId = userId
        self.topicId = topicId
        self.subtopicId = subtopicId
        self.text = text
        self.source = source
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case topicId = "topic_id"
        case subtopicId = "subtopic_id"
        case text
        case source
        case createdAt = "created_at"
    }
}

// MARK: - CollectionRow
/// User collections
public struct CollectionRow: Codable, Identifiable {
    public let id: UUID
    public let userId: UUID
    public var name: String
    public let createdAt: Date?
    
    public init(id: UUID, userId: UUID, name: String, createdAt: Date?) {
        self.id = id
        self.userId = userId
        self.name = name
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case createdAt = "created_at"
    }
}

// MARK: - CollectionItemRow
/// Items (facts) within a collection
public struct CollectionItemRow: Codable {
    public let collectionId: UUID
    public let userId: UUID
    public let factId: String
    public let createdAt: Date?
    
    public init(collectionId: UUID, userId: UUID, factId: String, createdAt: Date?) {
        self.collectionId = collectionId
        self.userId = userId
        self.factId = factId
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case collectionId = "collection_id"
        case userId = "user_id"
        case factId = "fact_id"
        case createdAt = "created_at"
    }
}

// MARK: - Date Decoding Helper
/// Extension to handle ISO8601 date decoding from Supabase
extension JSONDecoder {
    static var supabaseDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            
            // Try with fractional seconds first
            if let date = formatter.date(from: dateString) {
                return date
            }
            
            // Fallback to standard ISO8601
            formatter.formatOptions = [.withInternetDateTime]
            if let date = formatter.date(from: dateString) {
                return date
            }
            
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid date format: \(dateString)"
            )
        }
        return decoder
    }
}

/// Extension to handle ISO8601 date encoding for Supabase
extension JSONEncoder {
    static var supabaseEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        encoder.dateEncodingStrategy = .custom { date, encoder in
            var container = encoder.singleValueContainer()
            let dateString = formatter.string(from: date)
            try container.encode(dateString)
        }
        return encoder
    }
}

// MARK: - FactEngagementRow
/// Engagement metrics for facts
public struct FactEngagementRow: Codable {
    public let factId: UUID
    public let viewCount: Int64
    public let likeCount: Int64
    public let saveCount: Int64
    public let shareCount: Int64
    public let totalTimeSpentSeconds: Int64
    public let relatedFactsClicks: Int64
    public let userRatingsSum: Int
    public let userRatingsCount: Int
    public let trendingScore: Double
    public let lastEngagedAt: Date?
    public let updatedAt: Date?
    
    public init(
        factId: UUID,
        viewCount: Int64 = 0,
        likeCount: Int64 = 0,
        saveCount: Int64 = 0,
        shareCount: Int64 = 0,
        totalTimeSpentSeconds: Int64 = 0,
        relatedFactsClicks: Int64 = 0,
        userRatingsSum: Int = 0,
        userRatingsCount: Int = 0,
        trendingScore: Double = 0,
        lastEngagedAt: Date? = nil,
        updatedAt: Date? = nil
    ) {
        self.factId = factId
        self.viewCount = viewCount
        self.likeCount = likeCount
        self.saveCount = saveCount
        self.shareCount = shareCount
        self.totalTimeSpentSeconds = totalTimeSpentSeconds
        self.relatedFactsClicks = relatedFactsClicks
        self.userRatingsSum = userRatingsSum
        self.userRatingsCount = userRatingsCount
        self.trendingScore = trendingScore
        self.lastEngagedAt = lastEngagedAt
        self.updatedAt = updatedAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case factId = "fact_id"
        case viewCount = "view_count"
        case likeCount = "like_count"
        case saveCount = "save_count"
        case shareCount = "share_count"
        case totalTimeSpentSeconds = "total_time_spent_seconds"
        case relatedFactsClicks = "related_facts_clicks"
        case userRatingsSum = "user_ratings_sum"
        case userRatingsCount = "user_ratings_count"
        case trendingScore = "trending_score"
        case lastEngagedAt = "last_engaged_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - FactSourceRow
/// Source verification system
public struct FactSourceRow: Codable, Identifiable {
    public let id: UUID
    public let url: String
    public let sourceType: String?
    public let sourceName: String?
    public let verificationStatus: String?
    public let verifiedAt: Date?
    public let verifiedBy: UUID?
    public let verificationNotes: String?
    public let createdAt: Date?
    
    public init(
        id: UUID,
        url: String,
        sourceType: String? = nil,
        sourceName: String? = nil,
        verificationStatus: String? = nil,
        verifiedAt: Date? = nil,
        verifiedBy: UUID? = nil,
        verificationNotes: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.url = url
        self.sourceType = sourceType
        self.sourceName = sourceName
        self.verificationStatus = verificationStatus
        self.verifiedAt = verifiedAt
        self.verifiedBy = verifiedBy
        self.verificationNotes = verificationNotes
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case url
        case sourceType = "source_type"
        case sourceName = "source_name"
        case verificationStatus = "verification_status"
        case verifiedAt = "verified_at"
        case verifiedBy = "verified_by"
        case verificationNotes = "verification_notes"
        case createdAt = "created_at"
    }
}

// MARK: - FactVersionRow
/// Version history for facts
public struct FactVersionRow: Codable, Identifiable {
    public let id: UUID
    public let factId: UUID
    public let versionNumber: Int
    public let text: String
    public let changedFields: [String: Bool]?
    public let changedBy: UUID?
    public let changeReason: String?
    public let createdAt: Date?
    
    public init(
        id: UUID,
        factId: UUID,
        versionNumber: Int,
        text: String,
        changedFields: [String: Bool]? = nil,
        changedBy: UUID? = nil,
        changeReason: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.factId = factId
        self.versionNumber = versionNumber
        self.text = text
        self.changedFields = changedFields
        self.changedBy = changedBy
        self.changeReason = changeReason
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case factId = "fact_id"
        case versionNumber = "version_number"
        case text
        case changedFields = "changed_fields"
        case changedBy = "changed_by"
        case changeReason = "change_reason"
        case createdAt = "created_at"
    }
}

// MARK: - FactSubmissionRow
/// User-contributed facts awaiting review
public struct FactSubmissionRow: Codable, Identifiable {
    public let id: UUID
    public let text: String
    public let category: String?
    public let subcategory: String?
    public let tags: [String]?
    public let sourceUrl: String?
    public let submittedBy: UUID?
    public let submissionStatus: String?
    public let rejectionReason: String?
    public let reviewedBy: UUID?
    public let reviewedAt: Date?
    public let createdAt: Date?
    
    public init(
        id: UUID,
        text: String,
        category: String? = nil,
        subcategory: String? = nil,
        tags: [String]? = nil,
        sourceUrl: String? = nil,
        submittedBy: UUID? = nil,
        submissionStatus: String? = nil,
        rejectionReason: String? = nil,
        reviewedBy: UUID? = nil,
        reviewedAt: Date? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.text = text
        self.category = category
        self.subcategory = subcategory
        self.tags = tags
        self.sourceUrl = sourceUrl
        self.submittedBy = submittedBy
        self.submissionStatus = submissionStatus
        self.rejectionReason = rejectionReason
        self.reviewedBy = reviewedBy
        self.reviewedAt = reviewedAt
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case text
        case category
        case subcategory
        case tags
        case sourceUrl = "source_url"
        case submittedBy = "submitted_by"
        case submissionStatus = "submission_status"
        case rejectionReason = "rejection_reason"
        case reviewedBy = "reviewed_by"
        case reviewedAt = "reviewed_at"
        case createdAt = "created_at"
    }
}

// MARK: - FactSequenceRow
/// Learning paths/sequences
public struct FactSequenceRow: Codable, Identifiable {
    public let id: UUID
    public let name: String
    public let description: String?
    public let category: String?
    public let isPublic: Bool
    public let createdBy: UUID?
    public let createdAt: Date?
    public let updatedAt: Date?
    
    public init(
        id: UUID,
        name: String,
        description: String? = nil,
        category: String? = nil,
        isPublic: Bool = true,
        createdBy: UUID? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.category = category
        self.isPublic = isPublic
        self.createdBy = createdBy
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case category
        case isPublic = "is_public"
        case createdBy = "created_by"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - CategoryMetadataRow
/// Category metadata from category_metadata table
public struct CategoryMetadataRow: Codable, Identifiable {
    public let categoryName: String
    public let topicID: String
    public let iconName: String
    public let isPremium: Bool
    public let isFeatured: Bool
    public let displayOrder: Int
    public let createdAt: Date?
    public let updatedAt: Date?
    
    public var id: String { categoryName }
    
    public init(
        categoryName: String,
        topicID: String,
        iconName: String,
        isPremium: Bool,
        isFeatured: Bool,
        displayOrder: Int,
        createdAt: Date? = nil,
        updatedAt: Date? = nil
    ) {
        self.categoryName = categoryName
        self.topicID = topicID
        self.iconName = iconName
        self.isPremium = isPremium
        self.isFeatured = isFeatured
        self.displayOrder = displayOrder
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case categoryName = "category_name"
        case topicID = "topic_id"
        case iconName = "icon_name"
        case isPremium = "is_premium"
        case isFeatured = "is_featured"
        case displayOrder = "display_order"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - FactFlagRow
/// User reports on facts
public struct FactFlagRow: Codable, Identifiable {
    public let id: UUID
    public let factId: UUID
    public let flagType: String?
    public let flagReason: String?
    public let reportedBy: UUID?
    public let status: String?
    public let resolvedBy: UUID?
    public let resolvedAt: Date?
    public let resolutionNotes: String?
    public let createdAt: Date?
    
    public init(
        id: UUID,
        factId: UUID,
        flagType: String? = nil,
        flagReason: String? = nil,
        reportedBy: UUID? = nil,
        status: String? = nil,
        resolvedBy: UUID? = nil,
        resolvedAt: Date? = nil,
        resolutionNotes: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.factId = factId
        self.flagType = flagType
        self.flagReason = flagReason
        self.reportedBy = reportedBy
        self.status = status
        self.resolvedBy = resolvedBy
        self.resolvedAt = resolvedAt
        self.resolutionNotes = resolutionNotes
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case factId = "fact_id"
        case flagType = "flag_type"
        case flagReason = "flag_reason"
        case reportedBy = "reported_by"
        case status
        case resolvedBy = "resolved_by"
        case resolvedAt = "resolved_at"
        case resolutionNotes = "resolution_notes"
        case createdAt = "created_at"
    }
}

// MARK: - FactTagRow
/// Normalized tagging system
public struct FactTagRow: Codable, Identifiable {
    public let id: UUID
    public let name: String
    public let type: String?
    public let parentCategory: String?
    public let createdAt: Date?
    
    public init(
        id: UUID,
        name: String,
        type: String? = nil,
        parentCategory: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.parentCategory = parentCategory
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case type
        case parentCategory = "parent_category"
        case createdAt = "created_at"
    }
}

// MARK: - FactRelationshipRow
/// Related facts for rabbit-hole navigation
public struct FactRelationshipRow: Codable, Identifiable {
    public let id: UUID
    public let sourceFactId: UUID
    public let targetFactId: UUID
    public let relationshipType: String?
    public let strength: Int?
    public let clickCount: Int64
    public let createdAt: Date?
    
    public init(
        id: UUID,
        sourceFactId: UUID,
        targetFactId: UUID,
        relationshipType: String? = nil,
        strength: Int? = nil,
        clickCount: Int64 = 0,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.sourceFactId = sourceFactId
        self.targetFactId = targetFactId
        self.relationshipType = relationshipType
        self.strength = strength
        self.clickCount = clickCount
        self.createdAt = createdAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case sourceFactId = "source_fact_id"
        case targetFactId = "target_fact_id"
        case relationshipType = "relationship_type"
        case strength
        case clickCount = "click_count"
        case createdAt = "created_at"
    }
}
