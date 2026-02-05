//  Fact.swift
//  GoatApp
//
//  Basic Fact model used by FactManager and repositories.

import Foundation

public struct Fact: Identifiable, Codable, Hashable {
    public let id: String
    public let text: String
    public let category: String
    public let tags: [String]
    public let author: String?
    public let source: String?
    public var backgroundStyle: String?
    public var likeCount: Int?
    public var userCreated: Bool?
    
    public init(id: String, text: String, category: String, tags: [String] = [], author: String? = nil, source: String? = nil, backgroundStyle: String? = nil, likeCount: Int? = nil, userCreated: Bool? = nil) {
        self.id = id
        self.text = text
        self.category = category
        self.tags = tags
        self.author = author
        self.source = source
        self.backgroundStyle = backgroundStyle
        self.likeCount = likeCount
        self.userCreated = userCreated
    }
}
