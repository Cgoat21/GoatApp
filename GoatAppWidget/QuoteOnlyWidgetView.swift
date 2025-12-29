//
//  QuoteOnlyWidgetView.swift
//  GoatAppWidget
//
//  Clean, minimal view for quote-only widget
//

import WidgetKit
import SwiftUI

struct QuoteOnlyWidgetView: View {
    var entry: RandomFactEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallQuoteView(entry: entry)
        case .systemMedium:
            MediumQuoteView(entry: entry)
        case .accessoryRectangular:
            LockScreenQuoteView(entry: entry)
        case .accessoryInline:
            InlineWidgetView(entry: entry)
        case .accessoryCircular:
            CircularWidgetView(entry: entry)
        default:
            SmallQuoteView(entry: entry)
        }
    }
}

// MARK: - Small Quote View

struct SmallQuoteView: View {
    let entry: RandomFactEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(""")
                .font(.system(size: 24, weight: .light))
                .foregroundColor(.secondary)
                .offset(x: -4, y: -4)
            
            Text(entry.factText)
                .font(.system(size: 14, weight: .medium, design: .serif))
                .lineLimit(3)
                .minimumScaleFactor(0.8)
                .foregroundColor(.primary)
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Medium Quote View

struct MediumQuoteView: View {
    let entry: RandomFactEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(""")
                .font(.system(size: 32, weight: .light))
                .foregroundColor(.secondary)
                .offset(x: -6, y: -6)
            
            Text(entry.factText)
                .font(.system(size: 16, weight: .medium, design: .serif))
                .lineLimit(4)
                .minimumScaleFactor(0.9)
                .foregroundColor(.primary)
            
            Spacer()
            
            HStack {
                Spacer()
                Text("—")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Lock Screen Quote View

struct LockScreenQuoteView: View {
    let entry: RandomFactEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.factText)
                .font(.system(size: 11, weight: .medium, design: .serif))
                .lineLimit(2)
                .minimumScaleFactor(0.9)
        }
    }
}

