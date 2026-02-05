//
//  FactJSONDTO.swift
//  GoatApp
//
//  Data Transfer Object for parsing bundled fact JSON files
//

import Foundation

/// Data Transfer Object for parsing fact JSON from bundled files
public struct FactJSONDTO: Codable {
    let id: String
    let topic_id: String
    let subtopic_id: String?
    let text: String
    let source: String?
}

// MARK: - Mapping Helper

extension FactJSONDTO {
    /// Converts a FactJSONDTO to a FactItem
    /// - Returns: A FactItem with isUserCreated = false and createdAt = Date.distantPast
    func toFactItem() -> FactItem {
        FactItem(
            id: id,
            topicID: topic_id,
            subtopicID: subtopic_id,
            text: text,
            source: source,
            isUserCreated: false,
            createdAt: Date.distantPast
        )
    }
}

