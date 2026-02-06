import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct TopicCategoryCard: View {
    let category: TopicCategory
    let isSelected: Bool
    let isPremiumUser: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Image thumbnail area
            ZStack(alignment: .topTrailing) {
                Group {
                    if imageAvailable(name: category.thumbnailAsset) {
                        Image(category.thumbnailAsset)
                            .resizable()
                            .scaledToFill()
                    } else {
                        // Placeholder gradient
                        LinearGradient(
                            colors: [
                                AppTheme.primary.opacity(0.2),
                                AppTheme.primary.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .overlay(
                            Image(systemName: "photo")
                                .font(.title2)
                                .foregroundColor(AppTheme.textTertiary)
                        )
                    }
                }
                .frame(height: 130)
                .clipped()
                
                // Premium lock icon overlay
                if category.isPremium && !isPremiumUser {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "lock.fill")
                                .font(.caption)
                                .foregroundColor(.white)
                                .padding(6)
                                .background(
                                    Circle()
                                        .fill(AppTheme.primary.opacity(0.8))
                                )
                                .padding(8)
                        }
                        Spacer()
                    }
                }
                
                // Selected checkmark overlay
                if isSelected {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                                .background(
                                    Circle()
                                        .fill(AppTheme.accent)
                                )
                                .padding(8)
                        }
                    }
                }
            }
            
            // Bottom label bar
            HStack {
                Text(category.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                    .lineLimit(1)
                
                Spacer()
                
                if category.isPremium && !isPremiumUser {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.surface2)
        }
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusLarge, style: .continuous)
                .fill(AppTheme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusLarge, style: .continuous)
                .stroke(
                    isSelected ? AppTheme.accent : Color.clear,
                    lineWidth: 2
                )
        )
        .shadow(color: AppTheme.shadowColor, radius: AppTheme.shadowRadius, x: AppTheme.shadowOffset.width, y: AppTheme.shadowOffset.height)
    }
    
    private func imageAvailable(name: String) -> Bool {
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #elseif canImport(AppKit)
        return NSImage(named: name) != nil
        #else
        return false
        #endif
    }
}

