//
//  GoatAppExtBundle.swift
//  GoatAppExt
//
//  Created by Carson Hill on 12/28/25.
//

import WidgetKit
import SwiftUI

@main
struct GoatAppExtBundle: WidgetBundle {
    var body: some Widget {
        GoatAppExt()
        // Temporarily disabled to fix scheme configuration issue
        // GoatAppExtControl()
        // GoatAppExtLiveActivity()
    }
}
