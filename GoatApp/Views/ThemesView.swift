import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ThemesView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(WallpaperCatalog.all) { theme in
                    Button {
                        appState.setWallpaper(theme.assetName)
                        if appState.hapticsEnabled {
                            #if canImport(UIKit)
                            let generator = UIImpactFeedbackGenerator(style: .light)
                            generator.impactOccurred()
                            #endif
                        }
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            // Wallpaper preview
                            ZStack {
                                if wallpaperImageAvailable(name: theme.assetName) {
                                    Image(theme.assetName)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    // Placeholder gradient
                                    LinearGradient(
                                        colors: [
                                            Color.gray.opacity(0.3),
                                            Color.gray.opacity(0.1)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    Image(systemName: "photo")
                                        .font(.title)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .frame(height: 160)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(
                                        appState.selectedWallpaper == theme.assetName ? Color.blue : Color.clear,
                                        lineWidth: 3
                                    )
                            )
                            
                            // Premium badge
                            if theme.isPremium {
                                VStack {
                                    HStack {
                                        Spacer()
                                        Text("PREMIUM")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 3)
                                            .background(
                                                Capsule()
                                                    .fill(Color.orange)
                                            )
                                            .padding(8)
                                    }
                                    Spacer()
                                }
                            }
                            
                            // Checkmark overlay for selected
                            if appState.selectedWallpaper == theme.assetName {
                                VStack {
                                    Spacer()
                                    HStack {
                                        Spacer()
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.title2)
                                            .foregroundStyle(.white)
                                            .background(
                                                Circle()
                                                    .fill(Color.blue)
                                            )
                                            .padding(8)
                                    }
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    
                    // Theme name below
                    Text(theme.name)
                        .font(.caption)
                        .foregroundStyle(.primary)
                        .padding(.top, 4)
                }
            }
            .padding()
        }
        .navigationTitle("Wallpapers")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private func wallpaperImageAvailable(name: String) -> Bool {
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #elseif canImport(AppKit)
        return NSImage(named: name) != nil
        #else
        return false
        #endif
    }
}

#Preview {
    NavigationStack {
        ThemesView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}
