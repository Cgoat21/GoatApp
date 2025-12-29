//
//  WidgetsHomeInfoView.swift
//  GoatApp
//
//  Information screen for Home Screen widgets
//

import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif

struct WidgetsHomeInfoView: View {
    @EnvironmentObject private var router: Router
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Home Screen widgets")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Add widgets to your Home Screen to see random facts throughout the day.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.horizontal, 16)
                
                // Widget types
                VStack(alignment: .leading, spacing: 16) {
                    WidgetTypeCard(
                        title: "Random Fact",
                        description: "Shows a new random fact every 30 minutes",
                        icon: "sparkles"
                    )
                    
                    WidgetTypeCard(
                        title: "Fact of the Day",
                        description: "Get a new fact every day at midnight",
                        icon: "calendar"
                    )
                    
                    WidgetTypeCard(
                        title: "Topic Fact",
                        description: "Shows facts from a specific topic you choose",
                        icon: "square.stack.3d.up"
                    )
                    
                    WidgetTypeCard(
                        title: "Daily Quote",
                        description: "Inspirational quotes and philosophical thoughts",
                        icon: "quote.bubble"
                    )
                }
                .padding(.horizontal, 16)
                
                // Instructions
                VStack(alignment: .leading, spacing: 16) {
                    Text("How to add")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                    
                    InstructionStep(number: 1, text: "Long press on your Home Screen")
                    InstructionStep(number: 2, text: "Tap the \"+\" button in the top-left")
                    InstructionStep(number: 3, text: "Search for \"GoatApp\" or widget name")
                    InstructionStep(number: 4, text: "Select a widget size and tap \"Add Widget\"")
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

struct WidgetTypeCard: View {
    let title: String
    let description: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(.blue)
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.gray.opacity(0.2))
        .cornerRadius(16)
    }
}

struct InstructionStep: View {
    let number: Int
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(Color.blue)
                .clipShape(Circle())
            
            Text(text)
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
        }
    }
}

#Preview {
    NavigationStack {
        WidgetsHomeInfoView()
            .environmentObject(Router())
    }
}

