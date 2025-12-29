//
//  GoatAppWidget.swift
//  GoatAppWidget
//
//  Widget configuration for random fact widget
//

import WidgetKit
import SwiftUI

struct GoatAppWidget: Widget {
    let kind: String = "RandomFactWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RandomFactProvider()) { entry in
            RandomFactWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Random Fact")
        .description("Learn something new every time you unlock your phone.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

