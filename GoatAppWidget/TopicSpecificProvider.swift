//
//  TopicSpecificProvider.swift
//  GoatAppWidget
//
//  Timeline provider for topic-specific widget
//

import WidgetKit
import SwiftUI
import AppIntents

/// Timeline provider that shows facts from a specific topic
struct TopicSpecificProvider: IntentTimelineProvider {
    typealias Entry = RandomFactEntry
    typealias Intent = TopicSelectionIntent
    
    func placeholder(in context: Context) -> RandomFactEntry {
        RandomFactEntry.placeholder()
    }
    
    func getSnapshot(for configuration: TopicSelectionIntent, in context: Context, completion: @escaping (RandomFactEntry) -> Void) {
        let entry = createEntry(for: Date(), topicID: configuration.topic?.id)
        completion(entry)
    }
    
    func getTimeline(for configuration: TopicSelectionIntent, in context: Context, completion: @escaping (Timeline<RandomFactEntry>) -> Void) {
        var entries: [RandomFactEntry] = []
        let currentDate = Date()
        let calendar = Calendar.current
        
        let topicID = configuration.topic?.id
        
        // Create entries for the next 24 hours, updating every 30 minutes
        var entryDate = currentDate
        let endDate = calendar.date(byAdding: .hour, value: 24, to: currentDate) ?? currentDate
        
        while entryDate < endDate {
            let entry = createEntry(for: entryDate, topicID: topicID)
            entries.append(entry)
            
            // Advance by 30 minutes
            entryDate = calendar.date(byAdding: .minute, value: 30, to: entryDate) ?? endDate
        }
        
        // Reload policy: refresh after 30 minutes
        let reloadDate = calendar.date(byAdding: .minute, value: 30, to: currentDate) ?? currentDate
        let timeline = Timeline(entries: entries, policy: .after(reloadDate))
        completion(timeline)
    }
    
    /// Creates a timeline entry with a fact from the specified topic
    /// - Parameters:
    ///   - date: The date for this entry
    ///   - topicID: The topic ID to filter by
    /// - Returns: A RandomFactEntry with a fact from the specified topic
    private func createEntry(for date: Date, topicID: String?) -> RandomFactEntry {
        let provider = BaseWidgetFactProvider()
        if let fact = provider.loadFact(topicID: topicID) {
            return RandomFactEntry(
                date: date,
                factText: fact.text,
                topicID: fact.topicID,
                factID: fact.id
            )
        } else {
            // Fallback if no facts are available
            let topicName = topicID.flatMap { TopicsCatalog.topic(withID: $0)?.title } ?? "selected topic"
            return RandomFactEntry(
                date: date,
                factText: "No facts available for \(topicName). Check your interests in the app.",
                topicID: topicID ?? "general",
                factID: "fallback_1"
            )
        }
    }
}

