//
//  CMONNNLiveActivity.swift
//  CMONNN
//
//  Created by Carson Hill on 1/2/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct CMONNNAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct CMONNNLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CMONNNAttributes.self) { context in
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

extension CMONNNAttributes {
    fileprivate static var preview: CMONNNAttributes {
        CMONNNAttributes(name: "World")
    }
}

extension CMONNNAttributes.ContentState {
    fileprivate static var smiley: CMONNNAttributes.ContentState {
        CMONNNAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: CMONNNAttributes.ContentState {
         CMONNNAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: CMONNNAttributes.preview) {
   CMONNNLiveActivity()
} contentStates: {
    CMONNNAttributes.ContentState.smiley
    CMONNNAttributes.ContentState.starEyes
}
