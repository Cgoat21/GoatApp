//
//  RandomFactsProvider.swift
//  Widget
//
//  Timeline provider for Random Facts widget
//

import WidgetKit
import Foundation

struct RandomFactsProvider: TimelineProvider {
    func placeholder(in context: Context) -> FactWidgetEntry {
        FactWidgetEntry(
            date: Date(),
            fact: WidgetFact(
                id: "placeholder",
                text: "A day on Venus is longer than its year.",
                category: "Space"
            ),
            widgetType: .randomFacts,
            nextUpdateDate: Date().addingTimeInterval(3600),
            likedFacts: nil,
            currentIndex: nil
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (FactWidgetEntry) -> Void) {
        let fact = WidgetDataStore.shared.getRandomFact() ??
                   WidgetFact(id: "fallback", text: "Open GoatApp to sync facts", category: nil)
        
        let interval = WidgetDataStore.shared.getRandomFactsInterval()
        let nextUpdate = Date().addingTimeInterval(interval)
        
        let entry = FactWidgetEntry(
            date: Date(),
            fact: fact,
            widgetType: .randomFacts,
            nextUpdateDate: nextUpdate,
            likedFacts: nil,
            currentIndex: nil
        )
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<FactWidgetEntry>) -> Void) {
        let fact = WidgetDataStore.shared.getRandomFact() ??
                   WidgetFact(id: "fallback", text: "Open GoatApp to sync facts", category: nil)
        
        let interval = WidgetDataStore.shared.getRandomFactsInterval()
        let nextUpdate = Date().addingTimeInterval(interval)
        
        let entry = FactWidgetEntry(
            date: Date(),
            fact: fact,
            widgetType: .randomFacts,
            nextUpdateDate: nextUpdate,
            likedFacts: nil,
            currentIndex: nil
        )
        
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

