//
//  QuoteOnlyWidget.swift
//  GoatAppWidget
//
//  Widget configuration for quote-only widget
//

import WidgetKit
import SwiftUI

struct QuoteOnlyWidget: Widget {
    let kind: String = "QuoteOnlyWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteOnlyProvider()) { entry in
            QuoteOnlyWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Daily Quote")
        .description("Inspirational quotes and philosophical thoughts.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

