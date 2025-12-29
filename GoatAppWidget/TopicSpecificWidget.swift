//
//  TopicSpecificWidget.swift
//  GoatAppWidget
//
//  Widget configuration for topic-specific widget
//

import WidgetKit
import SwiftUI
import AppIntents

struct TopicSpecificWidget: Widget {
    let kind: String = "TopicSpecificWidget"
    
    var body: some WidgetConfiguration {
        IntentConfiguration(kind: kind, intent: TopicSelectionIntent.self, provider: TopicSpecificProvider()) { entry in
            RandomFactWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Topic Fact")
        .description("Shows facts from a specific topic you choose.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

