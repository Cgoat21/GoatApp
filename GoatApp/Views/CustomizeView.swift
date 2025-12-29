import SwiftUI

struct CustomizeView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    
    var body: some View {
        List {
            // Section A: Appearance
            Section("Appearance") {
                NavigationLink {
                    ThemesView()
                        .environmentObject(appState)
                        .environmentObject(router)
                } label: {
                    HStack {
                        Label("Wallpaper", systemImage: "photo")
                        Spacer()
                        Text(currentWallpaperName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                NavigationLink {
                    AppIconPickerView()
                        .environmentObject(appState)
                        .environmentObject(router)
                } label: {
                    HStack {
                        Label("App Icon", systemImage: "app.badge")
                        Spacer()
                        if appState.selectedAppIconName == nil {
                            Text("Default")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            Text(appState.selectedAppIconName ?? "")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            
            // Section B: Reading Experience
            Section("Reading Experience") {
                Toggle(isOn: $appState.showSourceLabels) {
                    Label("Show source/author", systemImage: "text.bubble")
                }
                .onChange(of: appState.showSourceLabels) { _, newValue in
                    appState.setShowSourceLabels(newValue)
                }
                
                Picker(selection: $appState.preferredFontStyle) {
                    ForEach(FontStyle.allCases, id: \.self) { style in
                        Text(style.rawValue).tag(style)
                    }
                } label: {
                    Label("Font style", systemImage: "textformat")
                }
                .onChange(of: appState.preferredFontStyle) { _, newValue in
                    appState.setPreferredFontStyle(newValue)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label("Text size", systemImage: "text.magnifyingglass")
                        Spacer()
                        Text(String(format: "%.0f%%", appState.textSizeScale * 100))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $appState.textSizeScale, in: 0.85...1.25, step: 0.05)
                        .onChange(of: appState.textSizeScale) { _, newValue in
                            appState.setTextSizeScale(newValue)
                        }
                }
                
                Picker(selection: $appState.swipeTransitionStyle) {
                    ForEach(SwipeTransitionStyle.allCases, id: \.self) { style in
                        Text(style.rawValue).tag(style)
                    }
                } label: {
                    Label("Swipe transition style", systemImage: "arrow.left.arrow.right")
                }
                .onChange(of: appState.swipeTransitionStyle) { _, newValue in
                    appState.setSwipeTransitionStyle(newValue)
                }
            }
            
            // Section C: Feedback
            Section("Feedback") {
                Toggle(isOn: $appState.hapticsEnabled) {
                    Label("Haptics", systemImage: "hand.tap")
                }
                .onChange(of: appState.hapticsEnabled) { _, newValue in
                    appState.setHapticsEnabled(newValue)
                }
            }
        }
        .navigationTitle("Customize")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private var currentWallpaperName: String {
        if let theme = WallpaperCatalog.all.first(where: { $0.assetName == appState.selectedWallpaper }) {
            return theme.name
        }
        return "Default"
    }
}

#Preview {
    NavigationStack {
        CustomizeView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}

