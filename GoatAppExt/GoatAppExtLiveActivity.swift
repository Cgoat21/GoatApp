//
//  GoatAppExtLiveActivity.swift
//  GoatAppExt
//
//  Created by Carson Hill on 12/28/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct GoatAppExtAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct GoatAppExtLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: GoatAppExtAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension GoatAppExtAttributes {
    fileprivate static var preview: GoatAppExtAttributes {
        GoatAppExtAttributes(name: "World")
    }
}

extension GoatAppExtAttributes.ContentState {
    fileprivate static var smiley: GoatAppExtAttributes.ContentState {
        GoatAppExtAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: GoatAppExtAttributes.ContentState {
         GoatAppExtAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: GoatAppExtAttributes.preview) {
   GoatAppExtLiveActivity()
} contentStates: {
    GoatAppExtAttributes.ContentState.smiley
    GoatAppExtAttributes.ContentState.starEyes
}
