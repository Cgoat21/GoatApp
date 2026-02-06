//
//  RandomFactsWidget.swift
//  Widget
//
//  Random Facts widget with user-configurable interval
//

import WidgetKit
import SwiftUI

struct RandomFactsWidget: Widget {
    let kind: String = "RandomFactsWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RandomFactsProvider()) { entry in
            RandomFactsWidgetView(entry: entry)
                .widgetContainerBackground(style: WidgetDataStore.shared.getWidgetBackgroundStyle(kind))
        }
        .configurationDisplayName("Random Facts")
        .description("Shows random facts that update at your chosen interval.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryInline])
    }
}

struct RandomFactsWidgetView: View {
    let entry: FactWidgetEntry
    @Environment(\.widgetFamily) var family
    
    private let kind = "RandomFactsWidget"
    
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
                    Text("RANDOM FACT")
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
                
                // Next update info
                let interval = WidgetDataStore.shared.getRandomFactsInterval()
                let intervalText = formatInterval(interval)
                Text("Updates every \(intervalText)")
                    .font(.caption2)
                    .foregroundColor(accentColor)
                    .lineLimit(1)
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
    
    private func formatInterval(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return hours == 1 ? "1 hour" : "\(hours) hours"
        } else if minutes > 0 {
            return minutes == 1 ? "1 minute" : "\(minutes) minutes"
        } else {
            return "\(Int(seconds)) seconds"
        }
    }
}

