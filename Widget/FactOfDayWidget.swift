//
//  FactOfDayWidget.swift
//  Widget
//
//  Fact of the Day widget with countdown timer
//

import WidgetKit
import SwiftUI

struct FactOfDayWidget: Widget {
    let kind: String = "FactOfDayWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: FactOfDayProvider()) { entry in
            FactOfDayWidgetView(entry: entry)
                .widgetContainerBackground(style: WidgetDataStore.shared.getWidgetBackgroundStyle(kind))
        }
        .configurationDisplayName("Fact of the Day")
        .description("A new fact every day with countdown to next update.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryInline])
    }
}

struct FactOfDayWidgetView: View {
    let entry: FactWidgetEntry
    @Environment(\.widgetFamily) var family
    
    private let kind = "FactOfDayWidget"
    
    private var showHeader: Bool { WidgetDataStore.shared.getWidgetShowHeader(kind) }
    private var accentColor: Color { WidgetAppearanceHelper.accentColor(for: WidgetDataStore.shared.getWidgetAccentColor(kind)) }
    private var textWeight: Font.Weight { WidgetAppearanceHelper.fontWeight(for: WidgetDataStore.shared.getWidgetTextWeight(kind)) }
    
    var body: some View {
        // Lock screen widgets - just the fact text, no container
        if family == .accessoryRectangular || family == .accessoryInline {
            Text(entry.fact.text)
                .font(.system(size: 13, weight: textWeight))
                .lineLimit(family == .accessoryInline ? 1 : 3)
                .multilineTextAlignment(.leading)
                .minimumScaleFactor(0.9)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            // Home screen widgets - with container and header
            VStack(alignment: .leading, spacing: spacing) {
                if showHeader {
                    Text("FACT OF THE DAY")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(accentColor)
                        .lineLimit(1)
                }
                
                // Fact text - adapts to widget size
                Text(entry.fact.text)
                    .font(fontSize.weight(textWeight))
                    .lineLimit(maxLines)
                    .multilineTextAlignment(.leading)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer(minLength: 0)
                
                // Countdown
                if let nextUpdate = entry.nextUpdateDate {
                    CountdownView(targetDate: nextUpdate, accentColor: accentColor)
                }
            }
            .padding(padding)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
    
    private var spacing: CGFloat {
        switch family {
        case .systemSmall: return 6
        case .systemMedium: return 8
        case .systemLarge: return 12
        default: return 8
        }
    }
    
    private var padding: CGFloat {
        switch family {
        case .systemSmall: return 10
        case .systemMedium: return 12
        case .systemLarge: return 16
        default: return 12
        }
    }
    
    private var fontSize: Font {
        switch family {
        case .systemSmall: return .caption
        case .systemMedium: return .subheadline
        case .systemLarge: return .body
        default: return .subheadline
        }
    }
    
    private var maxLines: Int {
        switch family {
        case .systemSmall: return 4
        case .systemMedium: return 6
        case .systemLarge: return 10
        default: return 6
        }
    }
}

struct CountdownView: View {
    let targetDate: Date
    var accentColor: Color = Color(.secondaryLabel)
    
    var body: some View {
        let timeRemaining = calculateCountdown(from: Date(), to: targetDate)
        
        HStack(spacing: 4) {
            Image(systemName: "clock")
                .font(.caption2)
                .foregroundColor(accentColor)
            Text("Next fact in \(timeRemaining)")
                .font(.caption2)
                .foregroundColor(accentColor)
                .lineLimit(1)
        }
    }
    
    private func calculateCountdown(from now: Date, to target: Date) -> String {
        let remaining = target.timeIntervalSince(now)
        
        if remaining <= 0 {
            return "0s"
        }
        
        let hours = Int(remaining) / 3600
        let minutes = (Int(remaining) % 3600) / 60
        
        if hours > 0 {
            return String(format: "%dh %dm", hours, minutes)
        } else if minutes > 0 {
            return String(format: "%dm", minutes)
        } else {
            return String(format: "%ds", Int(remaining))
        }
    }
}

