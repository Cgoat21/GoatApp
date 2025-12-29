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
        AppIconOption(id: nil, name: "Default", iconName: nil),
        AppIconOption(id: "IconA", name: "Icon A", iconName: "AppIcon-A"),
        AppIconOption(id: "IconB", name: "Icon B", iconName: "AppIcon-B"),
        AppIconOption(id: "IconC", name: "Icon C", iconName: "AppIcon-C"),
    ]
    
    var body: some View {
        List {
            if !alternateIconsConfigured {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 32))
                            .foregroundStyle(.secondary)
                        Text("App icon switching requires alternate icons configured in Info.plist.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                }
            }
            
            Section {
                ForEach(iconOptions) { option in
                    Button {
                        selectIcon(option)
                    } label: {
                        HStack(spacing: 16) {
                            // Icon preview
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: 60, height: 60)
                                
                                if let iconName = option.iconName, iconImageAvailable(name: iconName) {
                                    Image(iconName)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 60, height: 60)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                } else {
                                    Image(systemName: "app.badge")
                                        .font(.title)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            
                            Text(option.name)
                                .foregroundStyle(.primary)
                            
                            Spacer()
                            
                            if appState.selectedAppIconName == option.id {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationTitle("App Icon")
        .navigationBarTitleDisplayMode(.large)
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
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

