import SwiftUI

/// Image card tile with illustration, title, subtitle, and optional overlays
struct IllustrationTile: View {
    let imageName: String?
    let title: String
    let subtitle: String?
    let isLocked: Bool
    let isSelected: Bool
    let action: () -> Void
    
    init(
        imageName: String? = nil,
        title: String,
        subtitle: String? = nil,
        isLocked: Bool = false,
        isSelected: Bool = false,
        action: @escaping () -> Void
    ) {
        self.imageName = imageName
        self.title = title
        self.subtitle = subtitle
        self.isLocked = isLocked
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                // Image area
                ZStack {
                    if let imageName = imageName, UIImage(named: imageName) != nil {
                        Image(imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 120)
                            .clipped()
                    } else {
                        // Placeholder
                        ZStack {
                            LinearGradient(
                                colors: [
                                    AppTheme.colors.accent.opacity(0.3),
                                    AppTheme.colors.accent.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            
                            Image(systemName: "sparkles")
                                .font(.system(size: 32))
                                .foregroundColor(AppTheme.colors.accent.opacity(0.6))
                        }
                        .frame(height: 120)
                    }
                    
                    // Premium crown overlay (gold crown for locked/premium items)
                    if isLocked {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                                    .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 1)
                                    .padding(8)
                                    .background(
                                        Circle()
                                            .fill(Color.black.opacity(0.6))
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
                                    .font(.system(size: 24))
                                    .foregroundColor(AppTheme.colors.accent)
                                    .background(
                                        Circle()
                                            .fill(AppTheme.colors.surface)
                                    )
                                    .padding(8)
                            }
                        }
                    }
                }
                .frame(height: 120)
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: AppTheme.layout.radiusTile,
                        style: .continuous
                    )
                )
                
                // Bottom label area
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AppTheme.type.body)
                        .fontWeight(.semibold)
                        .foregroundColor(AppTheme.colors.textPrimary)
                        .lineLimit(1)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(AppTheme.type.captionSmall)
                            .foregroundColor(AppTheme.colors.textSecondary)
                            .lineLimit(2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(AppTheme.colors.surface2)
            }
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.layout.radiusTile, style: .continuous)
                    .stroke(AppTheme.colors.stroke, lineWidth: 1)
            )
            .shadow(
                color: AppTheme.colors.shadow,
                radius: AppTheme.layout.shadowRadius,
                x: AppTheme.layout.shadowOffset.width,
                y: AppTheme.layout.shadowOffset.height
            )
        }
        .buttonStyle(.plain)
    }
}

