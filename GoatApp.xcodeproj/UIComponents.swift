//  UIComponents.swift
//  GoatApp
//
//  Stubs for small reusable UI components referenced across the app.

import SwiftUI

struct SaveToCollectionSheet: View {
    let factID: String
    var body: some View {
        VStack(spacing: 12) {
            Text("Save to Collection")
                .font(.headline)
            Text("Fact ID: \(factID)")
                .font(.footnote)
                .foregroundColor(.secondary)
            Button("Close") {}
        }
        .padding()
        .presentationDetents([.medium])
    }
}

struct SyncBannerView: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "icloud").foregroundColor(.white)
            Text("Sign in to sync your likes and collections")
                .foregroundColor(.white)
            Spacer()
        }
        .padding()
        .background(Color.blue)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
