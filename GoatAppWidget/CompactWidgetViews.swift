//
//  CompactWidgetViews.swift
//  GoatAppWidget
//
//  Lock Screen compact widget views (accessoryInline, accessoryCircular)
//

import WidgetKit
import SwiftUI

// MARK: - Inline Widget View

struct InlineWidgetView: View {
    let entry: RandomFactEntry
    
    var body: some View {
        HStack(spacing: 4) {
            Text("Did you know")
                .font(.caption2)
                .foregroundColor(.secondary)
            Text("•")
                .font(.caption2)
                .foregroundColor(.secondary)
            Text(entry.factText)
                .font(.caption2)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }
}

// MARK: - Circular Widget View

struct CircularWidgetView: View {
    let entry: RandomFactEntry
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .fill(.ultraThinMaterial)
            
            VStack(spacing: 2) {
                // Emoji or icon based on topic
                Text(topicEmoji(for: entry.topicID))
                    .font(.system(size: 20))
                
                // Topic name (abbreviated)
                Text(topicAbbreviation(for: entry.topicID))
                    .font(.system(size: 8, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
    }
    
    private func topicEmoji(for topicID: String) -> String {
        switch topicID {
        case "science": return "🔬"
        case "space": return "🚀"
        case "animals": return "🐾"
        case "history": return "📜"
        case "money": return "💰"
        case "philosophy": return "💭"
        case "motivation": return "✨"
        case "religion-belief": return "🙏"
        default: return "💡"
        }
    }
    
    private func topicAbbreviation(for topicID: String) -> String {
        if let topic = TopicsCatalog.topic(withID: topicID) {
            // Return first 3-4 characters
            return String(topic.title.prefix(4)).uppercased()
        }
        return "FACT"
    }
}

