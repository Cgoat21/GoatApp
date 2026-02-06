//
//  WidgetBundle.swift
//  Widget
//
//  Main widget bundle containing all widget types
//

import WidgetKit
import SwiftUI

@main
struct GoatAppWidgetBundle: WidgetBundle {
    var body: some Widget {
        FactOfDayWidget()
        RandomFactsWidget()
    }
}
