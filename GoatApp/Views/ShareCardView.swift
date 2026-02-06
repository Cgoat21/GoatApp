import SwiftUI

/// SwiftUI view that represents the share card design
struct ShareCardView: View {
    let wallpaperAsset: String
    let factText: String
    let topicTitle: String?
    let source: String?
    let showWatermark: Bool
    
    init(
        wallpaperAsset: String,
        factText: String,
        topicTitle: String? = nil,
        source: String? = nil,
        showWatermark: Bool = true
    ) {
        self.wallpaperAsset = wallpaperAsset
        self.factText = factText
        self.topicTitle = topicTitle
        self.source = source
        self.showWatermark = showWatermark
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background wallpaper
                if wallpaperImageAvailable(name: wallpaperAsset) {
                    Image(wallpaperAsset)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                } else {
                    // Fallback gradient
                    LinearGradient(
                        colors: [AppTheme.bg, AppTheme.surface],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(width: geometry.size.width, height: geometry.size.height)
                }
                
                // Readability overlay
                LinearGradient(
                    colors: [
                        AppTheme.primary.opacity(0.0),
                        AppTheme.primary.opacity(0.15),
                        AppTheme.primary.opacity(0.25)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(width: geometry.size.width, height: geometry.size.height)
                
                // Content
                VStack(spacing: 16) {
                    Spacer()
                    
                    // Fact text
                    Text(factText)
                        .font(.system(size: 32, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .padding(.horizontal, 40)
                        .padding(.bottom, 20)
                    
                    // Topic label (optional)
                    if let topicTitle = topicTitle {
                        Text(topicTitle)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppTheme.textSecondary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(AppTheme.surface.opacity(0.8))
                            )
                            .padding(.bottom, 8)
                    }
                    
                    // Source (optional)
                    if let source = source, !source.isEmpty {
                        Text("— \(source)")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(AppTheme.textTertiary)
                            .padding(.bottom, 20)
                    }
                    
                    Spacer()
                    
                    // Watermark (optional)
                    if showWatermark {
                        Text("GoatApp")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AppTheme.textTertiary)
                            .padding(.bottom, 30)
                    }
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }
    }
    
    private func wallpaperImageAvailable(name: String) -> Bool {
        UIImage(named: name) != nil
    }
}

