//
//  RandomFactWidgetView.swift
//  GoatAppWidget
//
//  Widget view for displaying random facts
//

import WidgetKit
import SwiftUI

/// Main widget view that adapts to different widget families
struct RandomFactWidgetView: View {
    var entry: RandomFactEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .accessoryRectangular:
            LockScreenWidgetView(entry: entry)
        case .accessoryInline:
            InlineWidgetView(entry: entry)
        case .accessoryCircular:
            CircularWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Small Widget (Home Screen)

struct SmallWidgetView: View {
    let entry: RandomFactEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(entry.factText)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .lineLimit(4)
                .minimumScaleFactor(0.8)
                .foregroundColor(.primary)
            
            Spacer()
            
            // Topic label
            Text(topicName(for: entry.topicID))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Medium Widget (Home Screen)

struct MediumWidgetView: View {
    let entry: RandomFactEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(entry.factText)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .lineLimit(5)
                .minimumScaleFactor(0.9)
                .foregroundColor(.primary)
            
            Spacer()
            
            // Topic label with icon
            HStack(spacing: 4) {
                Image(systemName: topicIcon(for: entry.topicID))
                    .font(.caption2)
                Text(topicName(for: entry.topicID))
                    .font(.caption)
            }
            .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Lock Screen Widget

struct LockScreenWidgetView: View {
    let entry: RandomFactEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.factText)
                .font(.system(size: 12, weight: .medium))
                .lineLimit(2)
                .minimumScaleFactor(0.9)
            
            Text(topicName(for: entry.topicID))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Helper Functions

private func topicName(for topicID: String) -> String {
    // Try to find topic in TopicsCatalog
    if let topic = TopicsCatalog.topic(withID: topicID) {
        return topic.title
    }
    // Fallback to capitalized topic ID
    return topicID.capitalized
}

private func topicIcon(for topicID: String) -> String {
    // Try to find topic icon in TopicsCatalog
    if let topic = TopicsCatalog.topic(withID: topicID) {
        return topic.icon
    }
    // Fallback icon
    return "lightbulb"
}

