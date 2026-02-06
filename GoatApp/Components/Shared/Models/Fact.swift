//
//  Fact.swift
//  GoatApp
//
//  Fact data model for the main app
//

import Foundation

struct Fact: Identifiable, Codable, Hashable {
    let id: String
    let text: String
    let category: String
    let tags: [String]
    var source: String?
    var backgroundStyle: String?
    var likeCount: Int?
    var userCreated: Bool?
    
    // New fields for rabbit-hole content strategy
    var subcategory: String?
    var era: String? // FactEra rawValue
    var region: String? // FactRegion rawValue
    var noveltyScore: Int? // 1-100
    var difficulty: Int? // 1-5
    var textHash: String? // For de-duplication
    
    // New fields for enhanced database schema
    var rarityBase: Int? // 1-100
    var rarityCurrent: Int? // 1-100
    var addictivenessScore: Int? // 1-100
    var charCount: Int?
    var wordCount: Int?
    var sourceId: String? // UUID string
    var currentVersion: Int?
    
    init(
        id: String = UUID().uuidString,
        text: String,
        category: String,
        tags: [String] = [],
        source: String? = nil,
        backgroundStyle: String? = nil,
        likeCount: Int? = nil,
        userCreated: Bool? = nil,
        subcategory: String? = nil,
        era: String? = nil,
        region: String? = nil,
        noveltyScore: Int? = nil,
        difficulty: Int? = nil,
        textHash: String? = nil,
        rarityBase: Int? = nil,
        rarityCurrent: Int? = nil,
        addictivenessScore: Int? = nil,
        charCount: Int? = nil,
        wordCount: Int? = nil,
        sourceId: String? = nil,
        currentVersion: Int? = nil
    ) {
        self.id = id
        self.text = text
        self.category = category
        self.tags = tags
        self.source = source
        self.backgroundStyle = backgroundStyle
        self.likeCount = likeCount
        self.userCreated = userCreated
        self.subcategory = subcategory
        self.era = era
        self.region = region
        self.noveltyScore = noveltyScore
        self.difficulty = difficulty
        // Auto-generate text hash if not provided
        self.textHash = textHash ?? FactDeduplication.generateTextHash(text)
        self.rarityBase = rarityBase
        self.rarityCurrent = rarityCurrent
        self.addictivenessScore = addictivenessScore
        self.charCount = charCount
        self.wordCount = wordCount
        self.sourceId = sourceId
        self.currentVersion = currentVersion
    }
}

// MARK: - Fact Mode

enum FactMode: String, Codable, CaseIterable, Hashable {
    case random
    case favoritesOnly
    case mixed
}


