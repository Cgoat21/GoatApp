import SwiftUI
import Combine
#if canImport(UIKit)
import UIKit
#endif

struct HomeFeedView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var supabase: SupabaseService
    @EnvironmentObject private var syncEngine: SyncEngine
    @StateObject private var vm = FeedViewModel()
    @State private var showSaveToCollectionSheet = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background at zIndex 0 - no hit testing
                backgroundView
                    .zIndex(0)
                    .allowsHitTesting(false)
                
                // Main content at zIndex 1 - with swipe gesture
                contentViewWithGesture
                    .zIndex(1)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .offset(y: -geo.size.height * 0.05)
                
                // Top bar at zIndex 10 - always tappable
                topBar
                    .zIndex(10)
                    .allowsHitTesting(true)
                    .padding(.top, geo.safeAreaInsets.top + 8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                
                // Bottom bar at zIndex 10 - always tappable
                bottomBar
                    .zIndex(10)
                    .allowsHitTesting(true)
                    .padding(.bottom, max(24, geo.safeAreaInsets.bottom + 24))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                
                // Sync banner at zIndex 5 - above content but below buttons
                if appState.shouldShowSyncBanner && supabase.sessionUserID == nil {
                    syncBannerView
                        .zIndex(5)
                        .allowsHitTesting(true)
                        .padding(.bottom, geo.safeAreaInsets.bottom + 170)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                }
            }
            .onAppear {
                if vm.currentItem == nil {
                    vm.start(appState: appState, repo: FactRepository.shared)
                } else {
                    vm.updateAppState(appState)
                }
                if let item = vm.currentItem { appState.pushRecent(factID: item.id) }
            }
            .onChange(of: appState.selectedTopicID) {
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
            .onChange(of: appState.selectedSubtopicID) {
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
            .onChange(of: appState.selectedInterestTopicIDs) {
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
            .onChange(of: appState.userFacts.count) {
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SetCurrentFact"))) { notification in
                if let factID = notification.userInfo?["factID"] as? String {
                    vm.setCurrent(factID: factID)
                    appState.pushRecent(factID: factID)
                }
            }
            .onChange(of: vm.currentIndex) {
                if let item = vm.currentItem {
                    appState.pushRecent(factID: item.id)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ReloadFacts"))) { _ in
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
        }
    }
    
    // MARK: - Background View
    private var backgroundView: some View {
        Group {
            if wallpaperImageAvailable(name: appState.selectedWallpaper) {
                Image(appState.selectedWallpaper)
                    .resizable()
                    .scaledToFill()
                    .overlay(
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.0),
                                Color.black.opacity(0.15)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .allowsHitTesting(false)
                    )
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.88, green: 0.93, blue: 0.98),
                        Color(red: 1.00, green: 0.92, blue: 0.84)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Content View with Gesture
    private var contentViewWithGesture: some View {
        contentView(for: vm.currentItem)
            .id(vm.currentItem?.id ?? "none")
            .transition(appState.swipeTransitionStyle.transition)
            .animation(.easeInOut(duration: 0.25), value: vm.currentIndex)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 20)
                    .onEnded { value in
                        if value.translation.height < -60 {
                            nextItem()
                        }
                    }
            )
    }
    
    // MARK: - Content View
    private func contentView(for item: FeedItem?) -> some View {
        VStack(spacing: 12) {
            if let item = item {
                let baseFontSize = 30.0 * appState.textSizeScale
                Text(item.text)
                    .font(.system(size: baseFontSize, weight: .semibold, design: appState.preferredFontStyle.design))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.black.opacity(0.75))
                    .lineSpacing(6)
                    .padding(.horizontal, 28)

                if appState.showSourceLabels, let author = item.author, !author.isEmpty {
                    let authorFontSize = 16.0 * appState.textSizeScale
                    Text("— \(author)")
                        .font(.system(size: authorFontSize, weight: .regular, design: appState.preferredFontStyle.design))
                        .foregroundColor(.black.opacity(0.55))
                        .padding(.top, 2)
                }
                
                // TEMPORARY DEBUG: Remove after verifying onboarding + interests work
                VStack(spacing: 4) {
                    if let topicID = item.topicID {
                        Text("TopicID: \(topicID)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    Text("Filter: \(filterDebugText)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 8)
            } else {
                let loadingFontSize = 24.0 * appState.textSizeScale
                Text("Loading…")
                    .font(.system(size: loadingFontSize, weight: .semibold, design: appState.preferredFontStyle.design))
                    .foregroundColor(.black.opacity(0.5))
                    .padding(.horizontal, 28)
            }
        }
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            // Top-left Edit button
            RoundedSquareButton(systemName: "slider.horizontal.3") {
                router.push(.customize)
            }
            .accessibilityLabel("Customize")
            .padding(.leading, 16)
            
            Spacer()
            
            // Top-right Crown button
            RoundedSquareButton(systemName: "crown") {
                router.push(.premium)
            }
            .accessibilityLabel("Premium / Featured")
            .padding(.trailing, 16)
        }
    }
    
    // MARK: - Bottom Bar
    private var bottomBar: some View {
        VStack(spacing: 16) {
            // Bottom-center Share + Like row
            bottomCenterRow
            
            // Bottom row: General, Create, Profile
            HStack {
                // Bottom-left General button
                bottomLeftGeneral
                    .padding(.leading, 16)
                
                Spacer()
                
                // Bottom-right Create + Profile buttons
                bottomRightActions
                    .padding(.trailing, 16)
            }
        }
    }
    
    private var bottomLeftGeneral: some View {
        ZStack(alignment: .topTrailing) {
            Button {
                router.push(.generalExplore)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.grid.2x2")
                    Text("General")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(.plain)
            NewBadge()
                .offset(y: -14)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("General. New")
    }

    private var bottomRightActions: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .topTrailing) {
                RoundedSquareButton(systemName: "wand.and.stars") {
                    router.push(.myFacts)
                }
                NewBadge()
                    .offset(y: -14)
            }
            ZStack(alignment: .topTrailing) {
                Button {
                    print("PROFILE TAP ✅")
                    router.push(.profile)
                } label: {
                    Image(systemName: "person")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 52, height: 52)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                NewBadge()
                    .offset(y: -14)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var bottomCenterRow: some View {
        HStack(spacing: 40) {
            ShareLink(item: shareText) {
                IconCircle(systemName: "square.and.arrow.up")
            }
            .accessibilityLabel("Share")

            Button {
                if let item = vm.currentItem {
                    let wasFirstLike = appState.likedFactIDs.isEmpty
                    appState.toggleLike(factID: item.id)
                    if wasFirstLike && appState.likedFactIDs.count == 1 && supabase.sessionUserID == nil {
                        appState.triggerSyncBannerIfEligible()
                    }
                }
            } label: {
                let liked = vm.currentItem.map { appState.isLiked(id: $0.id) } ?? false
                IconCircle(systemName: liked ? "heart.fill" : "heart")
                    .foregroundStyle(liked ? .red : .primary)
            }
            .accessibilityLabel((vm.currentItem.map { appState.isLiked(id: $0.id) } ?? false) ? "Unlike" : "Like")
            .id("\(vm.currentItem?.id ?? "")-\(appState.likedFactIDs.contains(vm.currentItem?.id ?? "") ? "liked" : "unliked")")
            
            Button {
                if vm.currentItem != nil {
                    showSaveToCollectionSheet = true
                }
            } label: {
                let isSaved = vm.currentItem.map { appState.collectionCount(for: $0.id) > 0 } ?? false
                IconCircle(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    .foregroundStyle(isSaved ? .blue : .primary)
            }
            .accessibilityLabel("Save to Collection")
        }
        .sheet(isPresented: $showSaveToCollectionSheet) {
            if let factID = vm.currentItem?.id {
                SaveToCollectionSheet(factID: factID)
                    .environmentObject(appState)
                    .environmentObject(router)
                    .environmentObject(supabase)
            }
        }
    }
    
    private var syncBannerView: some View {
        SyncBannerView()
            .environmentObject(supabase)
            .environmentObject(syncEngine)
            .padding(.horizontal, 16)
    }

    // MARK: - Helper Methods
    private func wallpaperImageAvailable(name: String) -> Bool {
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #elseif canImport(AppKit)
        return NSImage(named: name) != nil
        #else
        return false
        #endif
    }

    private var shareText: String {
        if let item = vm.currentItem {
            if let author = item.author, !author.isEmpty {
                return "\"\(item.text)\" — \(author)"
            } else {
                return item.text
            }
        } else {
            return ""
        }
    }

    private func nextItem() {
        vm.next()
        if let item = vm.currentItem {
            appState.pushRecent(factID: item.id)
        }
        appState.markTodayStreakCompleted()
    }
    
    private var filterDebugText: String {
        if let topicID = appState.selectedTopicID {
            return "Topic: \(topicID)"
        } else if !appState.selectedInterestTopicIDs.isEmpty {
            return "Interests: \(appState.selectedInterestTopicIDs.count) topics"
        } else {
            return "All topics"
        }
    }
}

// MARK: - Reusable UI Bits
private struct RoundedSquareButton: View {
    let systemName: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 52, height: 52)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
    }
}

private struct IconCircle: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 20, weight: .semibold))
            .frame(width: 52, height: 52)
            .background(.ultraThinMaterial, in: Circle())
    }
}

private struct NewBadge: View {
    var body: some View {
        Text("NEW")
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(Color.pink)
            )
            .shadow(color: .black.opacity(0.12), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    HomeFeedView()
        .environmentObject(AppState())
        .environmentObject(Router())
}
