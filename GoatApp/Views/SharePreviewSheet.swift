import SwiftUI

/// Shows a preview of the share image before opening the system share sheet.
/// User sees exactly what they're sharing, then taps Share to open UIActivityViewController.
struct ShareImagePreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage
    let onShare: () -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                VStack(spacing: 20) {
                    Text("Preview")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.primary)
                        .padding(.top, 16)

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 420)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
                        .padding(.horizontal, 20)

                    Text("This is what you'll share")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.secondary)

                    Spacer()

                    Button {
                        dismiss()
                        onShare()
                    } label: {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .padding(.horizontal, 20)
                            .padding(.bottom, 24)
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .frame(width: 36, height: 36)
                            .background(Color(.tertiarySystemFill))
                            .clipShape(Circle())
                    }
                }
            }
        }
    }
}

struct SharePreviewSheet: View {
    @Environment(\.dismiss) private var dismiss

    let settings: SettingsStore
    let backgroundName: String?
    let onShare: (UIImage) -> Void

    // Replace this with "current fact/quote" later:
    private let sampleQuote = "Don't be afraid to start over. This time you're not starting alone."
    private let sampleSource = "Sample Source"

    @State private var previewImage: UIImage? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground().allowsHitTesting(false)

                VStack(spacing: 14) {
                    Text("Share Preview")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.black.opacity(0.85))
                        .padding(.top, 10)

                    if let previewImage {
                        Image(uiImage: previewImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 420)
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .shadow(radius: 12)
                            .padding(.horizontal, 16)
                    } else {
                        ProgressView().padding(.top, 30)
                    }

                    Spacer()

                    Button {
                        if let previewImage { onShare(previewImage) }
                    } label: {
                        Text("Share")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.mint)
                            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                            .padding(.horizontal, 16)
                            .padding(.bottom, 16)
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(width: 36, height: 36)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                }
            }
            .onAppear {
                Task { await buildPreview() }
            }
        }
    }

    @MainActor
    private func buildPreview() async {
        let img = ShareRenderer.renderShareImage(
            quote: sampleQuote,
            source: settings.showSourceLabels ? sampleSource : nil,
            categoryTitle: "Science",
            backgroundImageName: backgroundName,
            includeBackground: true,
            showWatermark: settings.showWatermarkOnShare,
            textSize: settings.textSize.homeFontSize
        )
        previewImage = img
    }
}

