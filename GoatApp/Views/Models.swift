import Foundation

public struct FactItem: Identifiable, Hashable, Codable {
    public let id: String
    public let topicID: String
    public let subtopicID: String?
    public let text: String
    public let source: String?
    public let isUserCreated: Bool
    public let createdAt: Date

    public init(id: String, topicID: String, subtopicID: String?, text: String, source: String?, isUserCreated: Bool, createdAt: Date) {
        self.id = id
        self.topicID = topicID
        self.subtopicID = subtopicID
        self.text = text
        self.source = source
        self.isUserCreated = isUserCreated
        self.createdAt = createdAt
    }
}

public struct FactCollection: Identifiable, Hashable, Codable {
    public let id: UUID
    public var name: String
    public var factIDs: [String]
    public let createdAt: Date

    public init(id: UUID, name: String, factIDs: [String], createdAt: Date) {
        self.id = id
        self.name = name
        self.factIDs = factIDs
        self.createdAt = createdAt
    }
}
