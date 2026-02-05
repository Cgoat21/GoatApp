//  Placeholders.swift
//  GoatApp
//
//  Minimal placeholder views for screens referenced in routing.

import SwiftUI

struct GeneralExploreView: View { var body: some View { placeholder("General Explore") } }
struct PremiumView: View { var body: some View { placeholder("Premium") } }
struct ManageInterestsView: View { var body: some View { placeholder("Manage Interests") } }
struct WidgetsLockInfoView: View { var body: some View { placeholder("Lock Screen Widgets") } }
struct LikedFactsView: View { var body: some View { placeholder("Liked Facts") } }
struct MyFactsView: View { var body: some View { placeholder("My Facts") } }
struct FactEditorView: View { let factID: String?; var body: some View { placeholder("Fact Editor \(factID ?? "new")") } }
struct CollectionsView: View { var body: some View { placeholder("Collections") } }
struct CollectionDetailView: View { let collectionID: UUID; var body: some View { placeholder("Collection Detail \(collectionID.uuidString.prefix(6))") } }
struct RecentQuotesView: View { var body: some View { placeholder("Recent Quotes") } }
struct CustomizeView: View { var body: some View { placeholder("Customize") } }

private func placeholder(_ title: String) -> some View {
    VStack(spacing: 12) {
        Image(systemName: "hammer")
            .font(.system(size: 48))
            .foregroundColor(.secondary)
        Text(title)
            .font(.title2.bold())
        Text("Placeholder screen")
            .foregroundColor(.secondary)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(.systemBackground))
}
