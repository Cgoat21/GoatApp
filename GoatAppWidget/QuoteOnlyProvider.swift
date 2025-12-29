//
//  QuoteOnlyProvider.swift
//  GoatAppWidget
//
//  Timeline provider for quote-only widget (motivation/philosophy)
//

import WidgetKit
import SwiftUI

/// Timeline provider that shows only quote-style facts (motivation/philosophy)
struct QuoteOnlyProvider: TimelineProvider {
    typealias Entry = RandomFactEntry
    
    func placeholder(in context: Context) -> RandomFactEntry {
        RandomFactEntry(
            date: Date(),
            factText: "The only way to do great work is to love what you do.",
            topicID: "philosophy",
            factID: "placeholder_quote"
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (RandomFactEntry) -> Void) {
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
    
    /// Creates a timeline entry with a quote-style fact
    /// - Parameter date: The date for this entry
    /// - Returns: A RandomFactEntry with a motivation/philosophy fact
    private func createEntry(for date: Date) -> RandomFactEntry {
        let provider = QuoteOnlyProviderType()
        if let fact = provider.loadFact(topicID: nil) {
            return RandomFactEntry(
                date: date,
                factText: fact.text,
                topicID: fact.topicID,
                factID: fact.id
            )
        } else {
            // Fallback if no quotes are available
            return RandomFactEntry(
                date: date,
                factText: "The journey of a thousand miles begins with a single step.",
                topicID: "philosophy",
                factID: "fallback_quote"
            )
        }
    }
}

