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

