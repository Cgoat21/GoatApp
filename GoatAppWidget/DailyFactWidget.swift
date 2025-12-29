//
//  DailyFactWidget.swift
//  GoatAppWidget
//
//  Widget configuration for daily fact widget
//

import WidgetKit
import SwiftUI

struct DailyFactWidget: Widget {
    let kind: String = "DailyFactWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DailyFactProvider()) { entry in
            RandomFactWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Fact of the Day")
        .description("Get a new fact every day at midnight.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

