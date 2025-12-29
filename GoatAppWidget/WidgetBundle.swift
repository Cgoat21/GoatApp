//
//  WidgetBundle.swift
//  GoatAppWidget
//
//  Widget bundle that includes all widget types
//

import WidgetKit
import SwiftUI

@main
struct GoatAppWidgetBundle: WidgetBundle {
    var body: some Widget {
        // Random Fact Widget (original)
        GoatAppWidget()
        
        // Daily Fact Widget
        DailyFactWidget()
        
        // Topic-Specific Widget
        TopicSpecificWidget()
        
        // Quote-Only Widget
        QuoteOnlyWidget()
    }
}

