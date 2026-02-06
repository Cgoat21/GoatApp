import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Data Model

struct ProfileTileItem: Identifiable {
    let id = UUID()
    let title: String
    let artAssetName: String   // placeholder asset name for later
    let actionKey: String      // debug id for routing
}

// MARK: - Profile View

struct ProfileView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @State private var showComingSoonAlert = false
    @State private var showMyFactsComingSoonAlert = false

    var body: some View {
        ZStack {
            // Background image (doesn't block taps)
            AppBackground()
            
            // Content
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    // Header row
                    HStack {
                        Text("Profile")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                        
                        Spacer()
                        
                        CircleIconButton(systemName: "gearshape.fill") {
                            print("Settings tapped")
                            router.push(.settings)
                        }
                    }
                    
                    // Premium: streak tracker. Non-premium: Unlock all banner.
                    if appState.isPremium {
                        ProfileStreakTrackerCard(streakCount: appState.streakCount) {
                            router.push(.streakCalendar)
                        }
                    } else {
                        PremiumBannerCard(
                            title: "Unlock all",
                            subtitle: "Access all categories, facts, themes, and remove ads!",
                            artAssetName: "banner_unlock_premium",
                            onTap: {
                                print("Premium tapped")
                                router.push(.premium)
                            }
                        )
                    }
                    
                    // 2x2 grid of tiles (uniform sizing)
                    let columns = [
                        GridItem(.flexible(), spacing: 14),
                        GridItem(.flexible(), spacing: 14)
                    ]
                    
                    LazyVGrid(columns: columns, spacing: 14) {
                        // App icon – premium
                        Button(action: {
                            print("App icon tapped")
                            if appState.isPremium {
                                router.push(.appIcon)
                            } else {
                                router.showPremiumSheet = true
                            }
                        }) {
                            ProfileSquareTileContent(
                                title: "App icon",
                                assetName: "tile_app_icon",
                                isPremium: true
                            )
                        }
                        .buttonStyle(.plain)
                        
                        // Watch tile – premium
                        Button(action: {
                            print("Watch tapped")
                            if appState.isPremium {
                                showComingSoonAlert = true
                            } else {
                                router.showPremiumSheet = true
                            }
                        }) {
                            ProfileSquareTileContent(
                                title: "Watch",
                                assetName: "tile_watch",
                                isPremium: true
                            )
                        }
                        .buttonStyle(.plain)
                        
                        ProfileSquareTile(
                            title: "Widgets",
                            assetName: "tile_widgets"
                        ) {
                            print("Widgets tapped")
                            router.push(.widgets)
                        }
                        
                        ProfileSquareTile(
                            title: "Reminders",
                            assetName: "tile_reminders"
                        ) {
                            print("Reminders tapped")
                            router.push(.reminders)
                        }
                    }
                    
                    // My content section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("My content")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                            .padding(.top, 6)
                        
                        VStack(spacing: 12) {
                            MyContentRow(
                                title: "Likes",
                                icon: "heart.fill",
                                isPremium: false
                            ) {
                                router.push(.likedFacts)
                            }
                            
                            MyContentRow(
                                title: "Collections",
                                icon: "square.stack.3d.up.fill",
                                isPremium: true
                            ) {
                                if appState.isPremium {
                                    router.push(.collections)
                                } else {
                                    router.showPremiumSheet = true
                                }
                            }
                            
                            MyContentRow(
                                title: "My Facts",
                                icon: "plus.square.fill",
                                isPremium: true
                            ) {
                                if appState.isPremium {
                                    showMyFactsComingSoonAlert = true
                                } else {
                                    router.showPremiumSheet = true
                                }
                            }
                            
                            MyContentRow(
                                title: "Recent Facts",
                                icon: "clock.fill",
                                isPremium: true
                            ) {
                                if appState.isPremium {
                                    router.push(.recentQuotes)
                                } else {
                                    router.showPremiumSheet = true
                                }
                            }
                            
                            MyContentRow(
                                title: "Content Preferences",
                                icon: "slider.horizontal.3",
                                isPremium: false
                            ) {
                                router.push(.manageInterests)
                            }
                        }
                    }
                    
                    Spacer(minLength: 18)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Coming soon", isPresented: $showComingSoonAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Watch support coming soon!")
        }
        .alert("Coming soon", isPresented: $showMyFactsComingSoonAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("My Facts is coming soon.")
        }
    }
}

// MARK: - Circle Icon Button

struct CircleIconButton: View {
    let systemName: String
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            print("CircleIconButton tapped: \(systemName)")
            action()
        }) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color(red: 0.15, green: 0.35, blue: 0.28))
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Theme.whiteButtonBackground)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Profile Streak Tracker Card (Premium only)

struct ProfileStreakTrackerCard: View {
    let streakCount: Int
    var onTap: (() -> Void)? = nil
    
    var body: some View {
        Button(action: { onTap?() }) {
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.14, green: 0.32, blue: 0.28),
                                Color(red: 0.10, green: 0.26, blue: 0.22)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.2),
                                Color.white.opacity(0.02)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                
                HStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(Theme.darkGreenIcon.opacity(0.25))
                            .frame(width: 56, height: 56)
                        Image(systemName: "flame.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.orange, Color(red: 1.0, green: 0.5, blue: 0.2)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(streakCount)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("day streak")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(24)
            }
            .frame(height: 120)
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.black.opacity(0.15), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Premium Banner Card

struct PremiumBannerCard: View {
    let title: String
    let subtitle: String
    let artAssetName: String
    let onTap: () -> Void
    
    var body: some View {
        Button(action: {
            print("PremiumBannerCard tapped")
            onTap()
        }) {
            ZStack(alignment: .leading) {
                // Banner background is the art surface (1600 × 800px @3x = 2:1 aspect ratio)
                // Constrain image to the rounded rectangle shape
                if UIImage(named: artAssetName) != nil {
                    Image(artAssetName)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 150)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                } else {
                    // Placeholder
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.35),
                                    Color.white.opacity(0.10)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 150)
                }
                
                // Text overlay on top
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Theme.darkGreenHeading)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.darkGreenBody)
                        .lineLimit(2)
                }
                .padding(20)
            }
            .frame(height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.black.opacity(0.2), lineWidth: 2)
                    .allowsHitTesting(false)
            )
            .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Profile Square Tile Content (shared layout for tile + optional premium crown)

struct ProfileSquareTileContent: View {
    let title: String
    let assetName: String
    var isPremium: Bool = false
    @EnvironmentObject private var appState: AppState
    
    private var showPremiumCrown: Bool {
        isPremium && !appState.isPremium
    }
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Theme.whiteButtonBackground)
            
            TileArtImage(assetName: assetName)
                .padding(22)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            
            if showPremiumCrown {
                VStack {
                    HStack {
                        Spacer()
                        Image(systemName: "crown.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
                            .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 1)
                            .padding(6)
                            .background(Circle().fill(Color.black.opacity(0.6)))
                            .padding(8)
                    }
                    Spacer()
                }
            }
            
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.buttonTextDark)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.86))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(12)
        }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .aspectRatio(1, contentMode: .fit)
    }
}

// MARK: - Profile Square Tile

struct ProfileSquareTile: View {
    let title: String
    let assetName: String
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            print("ProfileSquareTile tapped: \(title)")
            action()
        }) {
            ProfileSquareTileContent(title: title, assetName: assetName, isPremium: false)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Profile Background

struct ProfileBackground: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        GeometryReader { geo in
            // Solid professional dark green with very subtle gradient
            LinearGradient(
                colors: [
                    Color(red: 0.15, green: 0.35, blue: 0.28), // Dark forest green
                    Color(red: 0.12, green: 0.30, blue: 0.24)  // Slightly darker green
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - Art Tile Surface

struct ArtTileSurface: View {
    let assetName: String
    
    var body: some View {
        ZStack {
            if UIImage(named: assetName) != nil {
                Image(assetName)
                    .resizable()
                    .scaledToFill()        // IMPORTANT: fills full shape
                    .clipped()             // IMPORTANT: clip overflow
            } else {
                // Placeholder (still fills)
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.35),
                        Color.white.opacity(0.10)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                Text("ART:\n\(assetName)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.black.opacity(0.35))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.7)
                    .padding()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - My Content Row

struct MyContentRow: View {
    let title: String
    let icon: String
    var isPremium: Bool = false
    let onTap: () -> Void
    @EnvironmentObject private var appState: AppState
    
    private var isLocked: Bool {
        isPremium && !appState.isPremium
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Left icon in rounded background
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Theme.buttonTextDark)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Theme.darkGreenIcon.opacity(0.15))
                    )
                
                // Title
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Theme.buttonTextDark)
                
                Spacer()
                
                // Lock icon for premium when locked
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.darkGreenBody)
                }
                
                // Chevron right
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.darkGreenBody)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Theme.whiteButtonBackground)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}
