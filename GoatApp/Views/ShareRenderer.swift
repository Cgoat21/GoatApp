import SwiftUI
import UIKit

@MainActor
enum ShareRenderer {

    static func renderShareImage(
        quote: String,
        source: String?,
        categoryTitle: String?,
        backgroundImageName: String?,
        includeBackground: Bool,
        showWatermark: Bool,
        textSize: CGFloat
    ) -> UIImage {

        let view = SharePreviewCardView(
            quote: quote,
            source: source,
            categoryTitle: categoryTitle,
            backgroundImageName: backgroundImageName,
            includeBackground: includeBackground,
            showWatermark: showWatermark,
            textSize: textSize
        )
        .frame(width: 1080, height: 1920)

        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0
        return renderer.uiImage ?? UIImage()
    }
}

private struct SharePreviewCardView: View {
    let quote: String
    let source: String?
    let categoryTitle: String?
    let backgroundImageName: String?
    let includeBackground: Bool
    let showWatermark: Bool
    let textSize: CGFloat

    var body: some View {
        ZStack {
            // Wallpaper - full bleed
            if includeBackground, let name = backgroundImageName, UIImage(named: name) != nil {
                Image(name)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 1080, height: 1920)
                    .clipped()
            } else {
                LinearGradient(
                    colors: [Color.white, Color(.systemMint).opacity(0.25)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(width: 1080, height: 1920)
            }

            // Readability overlay (dark gradient for text contrast)
            LinearGradient(
                colors: [
                    Color.black.opacity(0),
                    Color.black.opacity(0.15),
                    Color.black.opacity(0.35)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: 1080, height: 1920)

            // Content - Instagram/TikTok style
            VStack(spacing: 24) {
                Spacer()

                // Fact text - large, bold, centered, white
                Text(quote)
                    .font(.system(size: textSize, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)
                    .padding(.horizontal, 80)

                // Category pill
                if let category = categoryTitle, !category.isEmpty {
                    Text(category)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.25))
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.4), lineWidth: 1)
                        )
                }

                // Source
                if let source = source, !source.isEmpty {
                    Text("— \(source)")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundColor(.white.opacity(0.9))
                }

                Spacer()

                // Subtle watermark - "My Curiosity" (positioned more in frame)
                if showWatermark {
                    Text("My Curiosity")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white.opacity(0.4))
                        .padding(.bottom, 120)
                }
            }
        }
    }
}
