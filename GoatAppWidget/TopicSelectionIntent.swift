//
//  TopicSelectionIntent.swift
//  GoatAppWidget
//
//  App Intent for topic selection in topic-specific widget
//

import AppIntents
import Foundation

/// App Intent for selecting a topic for the topic-specific widget
struct TopicSelectionIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Select Topic"
    static var description = IntentDescription("Choose a topic to show facts from")
    
    @Parameter(title: "Topic", description: "The topic to show facts from")
    var topic: TopicSelection?
    
    init() {
        self.topic = nil
    }
    
    init(topic: TopicSelection?) {
        self.topic = topic
    }
}

/// Topic selection option for App Intent
struct TopicSelection: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Topic"
    
    var id: String
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }
    
    var name: String
    
    static var defaultQuery = TopicQuery()
    
    static var allTopics: [TopicSelection] {
        TopicsCatalog.all.map { topic in
            TopicSelection(id: topic.id, name: topic.title)
        }
    }
}

/// Query for topic selection
struct TopicQuery: EntityQuery {
    func entities(for identifiers: [TopicSelection.ID]) async throws -> [TopicSelection] {
        TopicSelection.allTopics.filter { identifiers.contains($0.id) }
    }
    
    func suggestedEntities() async throws -> [TopicSelection] {
        // Return popular topics first
        let popularTopicIDs = ["science", "space", "animals", "history", "money"]
        return TopicSelection.allTopics.filter { popularTopicIDs.contains($0.id) }
    }
    
    func entities(matching string: String) async throws -> [TopicSelection] {
        TopicSelection.allTopics.filter { topic in
            topic.name.localizedCaseInsensitiveContains(string)
        }
    }
}

