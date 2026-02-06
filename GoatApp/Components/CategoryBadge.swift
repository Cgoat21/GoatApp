//
//  CategoryBadge.swift
//  GoatApp
//
//  Reusable category badge component
//

import SwiftUI

struct CategoryBadge: View {
    let categoryName: String
    let topicID: String
    
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    
    // Get category icon from DynamicCategoryManager (which gets it from Supabase)
    private var categoryIcon: String {
        return categoryManager.getIconName(for: categoryName)
    }
    
    // Get category name from DynamicCategoryManager or use provided name
    private var displayCategoryName: String {
        if let category = categoryManager.categories.first(where: { $0.topicID == topicID }) {
            return category.name
        }
        return categoryName
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: categoryIcon)
                .font(.system(size: 11))
            Text(displayCategoryName)
                .font(.system(size: 12, weight: .medium))
        }
        .foregroundColor(.secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(Color.secondary.opacity(0.1))
        )
    }
}
