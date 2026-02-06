import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Debug view to test all asset names
struct AssetsDebugView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                // Backgrounds
                SectionView(title: "Backgrounds") {
                    AssetTestRow(name: "bg_clouds_light", isImage: true)
                    AssetTestRow(name: "bg_clouds_soft", isImage: true)
                    AssetTestRow(name: "bg_clouds_dark", isImage: true)
                }
                
                // Illustrations
                SectionView(title: "Illustrations") {
                    AssetTestRow(name: "ill_books", isImage: true)
                    AssetTestRow(name: "ill_hearts", isImage: true)
                    AssetTestRow(name: "ill_notepad", isImage: true)
                    AssetTestRow(name: "ill_leaf", isImage: true)
                    AssetTestRow(name: "ill_daisy", isImage: true)
                    AssetTestRow(name: "ill_phone", isImage: true)
                    AssetTestRow(name: "ill_rocket", isImage: true)
                    AssetTestRow(name: "ill_astronaut", isImage: true)
                    AssetTestRow(name: "ill_treasure", isImage: true)
                }
                
                // Icons
                SectionView(title: "Icons") {
                    AssetTestRow(name: "ic_search", isImage: true)
                    AssetTestRow(name: "ic_check", isImage: true)
                    AssetTestRow(name: "ic_lock", isImage: true)
                    AssetTestRow(name: "ic_heart", isImage: true)
                    AssetTestRow(name: "ic_book", isImage: true)
                    AssetTestRow(name: "ic_pen", isImage: true)
                    AssetTestRow(name: "ic_leaf", isImage: true)
                    AssetTestRow(name: "ic_bell", isImage: true)
                    AssetTestRow(name: "ic_widgets", isImage: true)
                    AssetTestRow(name: "ic_reminders", isImage: true)
                    AssetTestRow(name: "ic_appicon", isImage: true)
                    AssetTestRow(name: "ic_lockscreen", isImage: true)
                    AssetTestRow(name: "ic_watch", isImage: true)
                    AssetTestRow(name: "ic_settings", isImage: true)
                    AssetTestRow(name: "ic_share", isImage: true)
                }
            }
            .padding(Theme.Spacing.md)
        }
        .background(CloudBackgroundView(variant: .light))
        .navigationTitle("Assets Debug")
    }
}

// MARK: - Helper Views

struct SectionView<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.Colors.textPrimary)
            
            content
        }
    }
}

struct AssetTestRow: View {
    let name: String
    let isImage: Bool
    
    var exists: Bool {
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #else
        return false
        #endif
    }
    
    var body: some View {
        HStack {
            // Try to show the image using SwiftUI Image (same as app uses)
            Group {
                Image(name)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
            }
            .background {
                // Fallback if image doesn't exist
                if !exists {
                    Image(systemName: "photo")
                        .font(.system(size: 24))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            }
            
            Text(name)
                .font(Theme.Typography.body)
                .foregroundColor(exists ? Theme.Colors.textPrimary : Theme.Colors.textTertiary)
            
            Spacer()
            
            if exists {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            } else {
                Text("Missing")
                    .font(Theme.Typography.caption)
                    .foregroundColor(.red)
            }
        }
        .padding(Theme.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.small)
                .fill(Theme.Colors.surface)
        )
    }
}

