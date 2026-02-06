//
//  AboutView.swift
//  GoatApp
//
//  About screen
//

import SwiftUI

struct AboutView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "sparkles")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("GoatApp")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Curiosity & Wonder Facts")
                    .font(.title3)
                    .foregroundColor(.secondary)
                
                Text("Discover fascinating facts about the world around you.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Spacer()
                
                VStack(spacing: 8) {
                    Text("Version 1.0.0")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .navigationTitle("About")
        }
    }
}

#Preview {
    AboutView()
}

