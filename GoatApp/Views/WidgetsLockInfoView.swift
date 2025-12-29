//
//  WidgetsLockInfoView.swift
//  GoatApp
//
//  Information screen for Lock Screen widgets
//

import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif

struct WidgetsLockInfoView: View {
    @EnvironmentObject private var router: Router
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Lock Screen widgets")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Add widgets to your Lock Screen to see facts at a glance.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.horizontal, 16)
                
                // Widget types
                VStack(alignment: .leading, spacing: 16) {
                    WidgetTypeCard(
                        title: "Rectangular",
                        description: "Shows fact text with topic label",
                        icon: "rectangle"
                    )
                    
                    WidgetTypeCard(
                        title: "Inline",
                        description: "Compact single-line format",
                        icon: "text.alignleft"
                    )
                    
                    WidgetTypeCard(
                        title: "Circular",
                        description: "Emoji and topic abbreviation",
                        icon: "circle.fill"
                    )
                }
                .padding(.horizontal, 16)
                
                // Instructions
                VStack(alignment: .leading, spacing: 16) {
                    Text("How to add")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                    
                    InstructionStep(number: 1, text: "Lock your device")
                    InstructionStep(number: 2, text: "Long press on the Lock Screen")
                    InstructionStep(number: 3, text: "Tap \"Customize\"")
                    InstructionStep(number: 4, text: "Tap the Lock Screen area")
                    InstructionStep(number: 5, text: "Tap \"+\" to add a widget")
                    InstructionStep(number: 6, text: "Search for \"GoatApp\" and select a widget")
                }
                .padding(.horizontal, 16)
                
                // Reload button
                Button {
                    #if canImport(WidgetKit)
                    WidgetCenter.shared.reloadAllTimelines()
                    #endif
                } label: {
                    Text("Reload widget timelines")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .padding(.vertical, 16)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        WidgetsLockInfoView()
            .environmentObject(Router())
    }
}

