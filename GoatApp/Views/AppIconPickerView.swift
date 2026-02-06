import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct AppIconPickerView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @State private var showError = false
    @State private var errorMessage = ""
    
    private let iconOptions: [AppIconOption] = [
        AppIconOption(id: nil, name: "Default", iconName: "AppIcon-A"),
        AppIconOption(id: "IconB", name: "Icon B", iconName: "AppIcon-B"),
        AppIconOption(id: "IconC", name: "Icon C", iconName: "AppIcon-C"),
        AppIconOption(id: "IconD", name: "Icon D", iconName: "AppIcon-D"),
        AppIconOption(id: "IconE", name: "Icon E", iconName: "AppIcon-E"),
        AppIconOption(id: "IconF", name: "Icon F", iconName: "AppIcon-F"),
    ]
    
    // Grid layout: 3 columns
    private let columns = [
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20)
    ]
    
    var body: some View {
        ZStack {
            AppBackground()
        ScrollView {
            VStack(spacing: 24) {
                if !alternateIconsConfigured {
                    VStack(spacing: 12) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 32))
                            .foregroundColor(Theme.darkGreenBody)
                        Text("App icon switching requires alternate icons configured in Info.plist.")
                            .font(.subheadline)
                            .foregroundColor(Theme.darkGreenBody)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .padding(.horizontal, 20)
                }
                
                // Icon grid
                LazyVGrid(columns: columns, spacing: 24) {
                    ForEach(iconOptions) { option in
                        iconButton(option: option)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
            }
        }
        .navigationTitle("App Icon")
        .navigationBarTitleDisplayMode(.inline)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Icon Button
    private func iconButton(option: AppIconOption) -> some View {
        Button {
            selectIcon(option)
        } label: {
            ZStack {
                // Icon preview
                if let iconName = option.iconName, iconImageAvailable(name: iconName) {
                    Image(iconName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                } else {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Theme.whiteButtonBackground)
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "app.badge")
                                .font(.title2)
                                .foregroundColor(Theme.darkGreenBody)
                        )
                }
                
                // Selected indicator
                if appState.selectedAppIconName == option.id {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Theme.darkGreenIcon, lineWidth: 3)
                        .frame(width: 80, height: 80)
                    
                    // Checkmark badge
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Theme.darkGreenIcon)
                                .background(
                                    Circle()
                                        .fill(Theme.whiteButtonBackground)
                                        .frame(width: 20, height: 20)
                                )
                                .offset(x: 4, y: 4)
                        }
                    }
                    .frame(width: 80, height: 80)
                }
            }
            .shadow(
                color: AppTheme.colors.shadow,
                radius: AppTheme.layout.shadowRadius,
                x: AppTheme.layout.shadowOffset.width,
                y: AppTheme.layout.shadowOffset.height
            )
        }
        .buttonStyle(.plain)
    }
    
    private var alternateIconsConfigured: Bool {
        #if canImport(UIKit)
        // Check if UIApplication supports alternate icons
        return UIApplication.shared.supportsAlternateIcons
        #else
        return false
        #endif
    }
    
    private func selectIcon(_ option: AppIconOption) {
        #if canImport(UIKit)
        guard alternateIconsConfigured else {
            // Still update appState even if not configured
            appState.setAppIcon(option.id)
            return
        }
        
        let iconName = option.id
        
        // If selecting default, pass nil
        UIApplication.shared.setAlternateIconName(iconName) { error in
            DispatchQueue.main.async {
                if let error = error {
                    errorMessage = "Failed to change app icon: \(error.localizedDescription)"
                    showError = true
                    print("App icon change error: \(error)")
                } else {
                    appState.setAppIcon(iconName)
                    if appState.hapticsEnabled {
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                    }
                }
            }
        }
        #else
        appState.setAppIcon(option.id)
        #endif
    }
    
    private func iconImageAvailable(name: String) -> Bool {
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #elseif canImport(AppKit)
        return NSImage(named: name) != nil
        #else
        return false
        #endif
    }
}

private struct AppIconOption: Identifiable {
    let id: String?
    let name: String
    let iconName: String?
    
    var identifier: String {
        id ?? "default"
    }
}

#Preview {
    NavigationStack {
        AppIconPickerView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}

