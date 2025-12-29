//
//  RemindersView.swift
//  GoatApp
//
//  Placeholder view for reminder settings
//

import SwiftUI

struct RemindersView: View {
    @EnvironmentObject private var router: Router
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "bell.badge")
                    .font(.system(size: 64))
                    .foregroundColor(.orange)
                    .padding(.top, 60)
                
                Text("Daily reminder settings")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Coming soon")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .background(Color.black.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        RemindersView()
            .environmentObject(Router())
    }
}

