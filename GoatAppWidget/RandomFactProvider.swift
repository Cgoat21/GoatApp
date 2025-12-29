//
//  RandomFactProvider.swift
//  GoatAppWidget
//
//  Timeline provider for the random fact widget
//

import WidgetKit
import SwiftUI

/// Timeline provider that selects random facts based on user interests
struct RandomFactProvider: TimelineProvider {
    typealias Entry = RandomFactEntry
    
    func placeholder(in context: Context) -> RandomFactEntry {
        RandomFactEntry.placeholder()
    }
    
    func getSnapshot(in context: Context, completion: @escaping (RandomFactEntry) -> Void) {
        // For previews and snapshots, return a static example
        let entry = createEntry(for: Date())
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<RandomFactEntry>) -> Void) {
        var entries: [RandomFactEntry] = []
        let currentDate = Date()
        let calendar = Calendar.current
        
        // Create entries for the next 24 hours, updating every 30 minutes
        var entryDate = currentDate
        let endDate = calendar.date(byAdding: .hour, value: 24, to: currentDate) ?? currentDate
        
        while entryDate < endDate {
            let entry = createEntry(for: entryDate)
            entries.append(entry)
            
            // Advance by 30 minutes
            entryDate = calendar.date(byAdding: .minute, value: 30, to: entryDate) ?? endDate
        }
        
        // Reload policy: refresh after 30 minutes
        let reloadDate = calendar.date(byAdding: .minute, value: 30, to: currentDate) ?? currentDate
        let timeline = Timeline(entries: entries, policy: .after(reloadDate))
        completion(timeline)
    }
    
    /// Creates a timeline entry with a random fact
    /// - Parameter date: The date for this entry
    /// - Returns: A RandomFactEntry with a randomly selected fact
    private func createEntry(for date: Date) -> RandomFactEntry {
        let provider = BaseWidgetFactProvider()
        if let fact = provider.loadFact(topicID: nil) {
            return RandomFactEntry(
                date: date,
                factText: fact.text,
                topicID: fact.topicID,
                factID: fact.id
            )
        } else {
            // Fallback if no facts are available
            return RandomFactEntry(
                date: date,
                factText: "No facts available. Check your interests in the app.",
                topicID: "general",
                factID: "fallback_1"
            )
        }
    }
}

