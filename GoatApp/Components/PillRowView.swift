import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Pill-shaped row for topic lists
struct PillRowView: View {
    let topic: NewTopicRow
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: Theme.Spacing.sm) {
                // Icon (if available)
                if let iconName = topic.iconName {
                    Image(iconName)
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundColor(Theme.Colors.textPrimary)
                }
                
                // Title
                Text(topic.title)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Spacer()
                
                // Lock icon (if locked)
                if topic.isLocked {
                    Image("ic_lock")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm + 2)
            .background(
                Capsule()
                    .fill(Theme.Colors.surface)
                    .overlay(
                        Capsule()
                            .stroke(Theme.Colors.border, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

