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
    @EnvironmentObject private var settings: SettingsStore
    @StateObject private var vm = FeedViewModel()
    @State private var showSaveToCollectionSheet = false
    @State private var likeBursts: [LikeBurst] = []
    @State private var heartButtonScale: CGFloat = 1.0
    @State private var showStreakCelebration = false
    @State private var showShareSheet = false
    @State private var showSharePreviewSheet = false
    @State private var sharePreviewImage: UIImage? = nil
    @State private var shareItems: [Any] = []
    /// When true, present system share sheet in preview's onDismiss so it opens after the preview has fully closed.
    @State private var shareSheetPendingAfterPreviewDismiss = false
    /// Show one-time hint after first share sheet dismiss ("if sharing didn't work, try again").
    @State private var showFirstShareHintAlert = false
    @State private var showScreenshotPrompt = false
    @State private var screenshotShareImage: UIImage? = nil
    @State private var isRenderingShareImage = false
    @State private var likeButtonPosition: CGPoint? = nil
    @State private var showFlagFactSheet = false
    @State private var currentFactSourceStatus: String? = nil
    @State private var lastTapTime: Date? = nil
    @State private var lastTapLocation: CGPoint? = nil

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .center) {
                // Background at zIndex 0 - no hit testing
                backgroundView
                    .zIndex(0)
                    .allowsHitTesting(false)
                    .frame(width: geo.size.width, height: geo.size.height)
                
                // Main content at zIndex 1 - with swipe gesture (centered)
                contentViewWithGesture(geometry: geo)
                    .zIndex(1)
                    .frame(width: geo.size.width, height: geo.size.height)
                
                // Top bar at zIndex 10 - always tappable
                topBar
                    .zIndex(10)
                    .allowsHitTesting(true)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, geo.safeAreaInsets.top)
                
                // Bottom bar at zIndex 10 - always tappable
                bottomBar(geometry: geo)
                    .zIndex(10)
                    .allowsHitTesting(true)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, geo.safeAreaInsets.bottom + 8)
                
                // Sync banner at zIndex 5 - above content but below buttons
                if appState.shouldShowSyncBanner && supabase.sessionUserID == nil {
                    syncBannerView
                        .zIndex(5)
                        .allowsHitTesting(true)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, geo.safeAreaInsets.bottom + 170)
                }
                
                // Visual overlays - properly configured to not interfere with pager transitions
                // Like animation overlay at zIndex 8 - above content, below buttons
                // .allowsHitTesting(false) ensures these overlays don't block gestures or cause visual overlap
                LikeAnimationOverlay(bursts: likeBursts)
                    .zIndex(8)
                    .allowsHitTesting(false) // Visual-only overlay - doesn't interfere with pager
                    .frame(width: geo.size.width, height: geo.size.height)
                    .coordinateSpace(name: "animationSpace")
                
                // Streak celebration overlay at zIndex 9 - above everything except buttons
                // .allowsHitTesting(false) ensures it doesn't block gestures during pager transitions
                if let celebration = appState.activeStreakCelebration {
                    StreakCelebrationOverlay(celebration: celebration, isPresented: Binding(
                        get: { showStreakCelebration },
                        set: { newValue in
                            showStreakCelebration = newValue
                            if !newValue {
                                // Clear celebration when dismissed
                                Task { @MainActor in
                                    try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
                                    appState.activeStreakCelebration = nil
                                }
                            }
                        }
                    ))
                    .zIndex(9)
                    .allowsHitTesting(false) // Visual-only overlay - doesn't interfere with pager
                    .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .coordinateSpace(name: "animationSpace")
            .onAppear {
                // Only refresh when feed is empty so returning to feed preserves deck and position
                if vm.items.isEmpty {
                    vm.refresh(appState: appState, repo: FactRepository.shared)
                }
                // Reset pull animation state to ensure gestures work immediately
                pullDragOffset = 0
                pullIsSnapping = false
                pullHasDragged = false
                pullLastDragDistance = 0
                
                if let item = vm.currentItem {
                    appState.pushRecent(factID: item.id)
                    // Track view
                    if let factUUID = UUID(uuidString: item.id) {
                        FactService.shared.trackFactView(factId: factUUID)
                    }
                    // Load source verification status
                    Task {
                        await loadSourceStatus(factId: item.id)
                    }
                }
            }
            .onChange(of: appState.selectedTopicID) { _, _ in
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
            .onChange(of: appState.selectedSubtopicID) { _, _ in
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
            .onChange(of: appState.selectedInterestTopicIDs) { _, _ in
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
            .onChange(of: appState.userFacts.count) { _, _ in
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.userDidTakeScreenshotNotification)) { _ in
                handleScreenshot()
            }
            .onReceive(NotificationCenter.default.publisher(for: .setCurrentFact)) { notification in
                if let factID = notification.userInfo?["factID"] as? String {
                    vm.setCurrent(factID: factID)
                    appState.pushRecent(factID: factID)
                }
            }
            .onChange(of: vm.currentIndex) { _, _ in
                if let item = vm.currentItem {
                    appState.pushRecent(factID: item.id)
                    // Track view
                    if let factUUID = UUID(uuidString: item.id) {
                        FactService.shared.trackFactView(factId: factUUID)
                    }
                    // Load source verification status
                    Task {
                        await loadSourceStatus(factId: item.id)
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .reloadFacts)) { _ in
                vm.refresh(appState: appState, repo: FactRepository.shared)
            }
            .onChange(of: appState.selectedWallpaper) { _, _ in
                // Force content view to realign when wallpaper changes
                // The .id() modifier on backgroundView already handles the background update
            }
        }
    }
    
    // MARK: - Background View
    private var backgroundView: some View {
        GeometryReader { geo in
            ZStack {
                // Embedded wallpaper background - properly integrated into the view hierarchy
                let wallpaperName = appState.selectedWallpaper
                if wallpaperImageAvailable(name: wallpaperName) {
                    Image(wallpaperName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .contentShape(Rectangle())
                        .transition(.opacity.animation(.easeInOut(duration: 0.3)))
                        .id("wallpaper-\(wallpaperName)") // Unique ID forces view update when wallpaper changes
                } else {
                    // Fallback gradient for missing wallpapers
                            LinearGradient(
                                colors: [
                            Color(red: 0.88, green: 0.93, blue: 0.98),
                            Color(red: 1.00, green: 0.92, blue: 0.84)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                    .frame(width: geo.size.width, height: geo.size.height)
                    .transition(.opacity.animation(.easeInOut(duration: 0.3)))
                    .id("fallback-\(wallpaperName)")
                }
                
                // Text readability overlay - ensures content remains readable over any wallpaper
                    LinearGradient(
                        colors: [
                        AppTheme.primary.opacity(0.0),
                        AppTheme.primary.opacity(0.35)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                .allowsHitTesting(false)
                    .frame(width: geo.size.width, height: geo.size.height)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
            .clipped()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.all)
        .allowsHitTesting(false) // Critical: prevents background from intercepting gestures
    }
    
    // MARK: - Content View with Gesture
    @ViewBuilder
    private func contentViewWithGesture(geometry: GeometryProxy) -> some View {
        ZStack {
            // Next/Previous fact sliding in (only visible during transition)
            if let next = preloadedNextItem, isTransitioning {
                let nextOffset: CGFloat = pullDragOffset < 0 
                    ? geometry.size.height + pullDragOffset  // Swiping up: next comes from bottom
                    : pullDragOffset - geometry.size.height  // Swiping down: previous comes from top
                
                contentView(for: next, geometry: geometry)
                    .id("next-\(next.id)")
                    .offset(y: nextOffset)
                    .opacity(abs(pullDragOffset) > 20 ? 1 : 0) // Show when dragging
            }
            
            // Current fact sliding out
            contentView(for: vm.currentItem, geometry: geometry)
                .id("\(vm.currentItem?.id ?? "none")-\(appState.selectedWallpaper)")
                .offset(y: pullDragOffset)
                .opacity({
                    if abs(pullDragOffset) > 20 {
                        let opacityValue = CGFloat(1.0) - (abs(pullDragOffset) / geometry.size.height)
                        return max(CGFloat(0.0), opacityValue)
                    } else {
                        return CGFloat(1.0)
                    }
                }()) // Fade out as it slides
        }
        .contentShape(Rectangle())
        .highPriorityGesture(pullDragGesture(pageHeight: geometry.size.height))
        .simultaneousGesture(doubleTapGesture(in: geometry))
        .onChange(of: vm.currentIndex) { _, _ in
            // Preload next fact when index changes
            preloadNextFact()
        }
        .onAppear {
            // Preload next fact on appear
            preloadNextFact()
        }
    }
    
    // MARK: - Preload Next Fact
    private func preloadNextFact() {
        let nextIndex = vm.currentIndex + 1
        if nextIndex < vm.items.count {
            preloadedNextItem = vm.items[nextIndex]
        } else {
            // If at end, preload first item (circular)
            preloadedNextItem = vm.items.first
        }
    }
    
    // MARK: - Pull Animation State
    @State private var pullDragOffset: CGFloat = 0
    @State private var pullIsSnapping: Bool = false
    @State private var pullHasDragged: Bool = false
    @State private var pullLastDragDistance: CGFloat = 0
    @State private var preloadedNextItem: FeedItem? = nil // Preloaded next fact
    @State private var isTransitioning: Bool = false // Track if we're in transition
    
    private func pullDragGesture(pageHeight: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 10, coordinateSpace: .local)
            .onChanged { value in
                guard !pullIsSnapping else { return }

                let translation = value.translation.height
                let absTranslation = abs(translation)

                // Mark as dragged for double-tap gate
                if absTranslation > 8 {
                    pullHasDragged = true
                }
                pullLastDragDistance = absTranslation
                
                // Preload next/previous fact when user starts dragging
                if translation < -20 && !isTransitioning {
                    // Swiping up - preload next fact
                    isTransitioning = true
                    preloadNextFact()
                } else if translation > 20 && !isTransitioning {
                    // Swiping down - preload previous fact (premium feature, and only if not at start)
                    if appState.isPremium && vm.currentIndex > 0 {
                        isTransitioning = true
                        let prevIndex = vm.currentIndex - 1
                        if prevIndex >= 0 && prevIndex < vm.items.count {
                            preloadedNextItem = vm.items[prevIndex]
                        }
                    }
                    // Non-premium users or at start of deck: don't preload
                } else if abs(translation) < 10 {
                    // Reset if user cancels drag
                    isTransitioning = false
                }

                // Clamp: prevent dragging past ends
                // Allow small drag down for non-premium (visual feedback) but limit it
                let maxDragDownForNonPremium: CGFloat = 50 // Allow up to 50pt drag down before blocking
                let paywallTriggerThreshold: CGFloat = 30 // Show paywall after 30pt drag down
                let startOfDeckRubberBandFactor: CGFloat = 0.2 // Resistance when at first fact - visibly blocks swipe
                let startOfDeckMaxDrag: CGFloat = 45 // Max pixels the card can move when blocked
                
                if !appState.isPremium && translation > 0 {
                    // Not premium - allow small drag down for visual feedback, then clamp
                    pullDragOffset = min(translation, maxDragDownForNonPremium)
                    
                    // Show paywall when user drags down past threshold
                    if translation > paywallTriggerThreshold && !router.showPremiumSheet {
                        router.showPremiumSheet = true
                        pullHasDragged = false
                        pullLastDragDistance = 0
                        // Bounce back to center when paywall shows
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            pullDragOffset = 0
                        }
                    }
                } else if vm.currentIndex == 0 && translation > 0 {
                    // At start of deck - visibly block swipe down with rubber-band resistance
                    pullDragOffset = min(translation * startOfDeckRubberBandFactor, startOfDeckMaxDrag)
                } else if vm.currentIndex == vm.items.count - 1 && translation < 0 {
                    pullDragOffset = min(0, translation)
                } else {
                    pullDragOffset = translation
                }
            }
            .onEnded { value in
                guard !pullIsSnapping else { return }
                pullIsSnapping = true

                let threshold = pageHeight * 0.22
                let velocity = value.predictedEndTranslation.height - value.translation.height
                let shouldNavigate = abs(pullDragOffset) > threshold || abs(velocity) > threshold * 2

                func finishSnap() {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
                        pullHasDragged = false
                        pullLastDragDistance = 0
                    }
                }

                if shouldNavigate {
                    // Swipe up (negative) = next, swipe down (positive) = previous
                    let negativeThreshold = 0 - threshold
                    let negativeThreshold2 = 0 - (threshold * 2)
                    if pullDragOffset < negativeThreshold || velocity < negativeThreshold2 {
                        // Next
                        if vm.currentIndex < vm.items.count - 1 {
                            // Smooth animation - current slides up, next slides in from bottom
                            let negativePageHeight = 0 - pageHeight
                            withAnimation(.easeOut(duration: 0.3)) {
                                pullDragOffset = negativePageHeight
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                nextItem()
                                var t = Transaction()
                                t.disablesAnimations = true
                                withTransaction(t) {
                                    pullDragOffset = 0
                                    isTransitioning = false
                                }
                                pullIsSnapping = false
                                finishSnap()
                                // Preload next fact after transition
                                preloadNextFact()
                            }
                        } else {
                            withAnimation(.easeOut(duration: 0.22)) {
                                pullDragOffset = 0
                                isTransitioning = false
                            }
                            pullIsSnapping = false
                            finishSnap()
                        }
                    } else if pullDragOffset > threshold || velocity > threshold * 1.5 {
                        // Previous - Premium feature
                        if !appState.isPremium {
                            // Show paywall for non-premium users
                            router.showPremiumSheet = true
                            // Bounce back to center with spring animation
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                pullDragOffset = 0
                                isTransitioning = false
                            }
                            pullIsSnapping = false
                            finishSnap()
                        } else if vm.currentIndex > 0 {
                            // Premium user - allow swipe down
                            // Smooth animation - current slides down, previous slides in from top
                            withAnimation(.easeOut(duration: 0.3)) {
                                pullDragOffset = pageHeight
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                previousItem()
                                var t = Transaction()
                                t.disablesAnimations = true
                                withTransaction(t) {
                                    pullDragOffset = 0
                                    isTransitioning = false
                                }
                                pullIsSnapping = false
                                finishSnap()
                                // Preload next fact after transition
                                preloadNextFact()
                            }
                        } else {
                            withAnimation(.easeOut(duration: 0.22)) {
                                pullDragOffset = 0
                                isTransitioning = false
                            }
                            pullIsSnapping = false
                            finishSnap()
                        }
                    } else {
                        withAnimation(.easeOut(duration: 0.22)) {
                            pullDragOffset = 0
                            isTransitioning = false
                        }
                        pullIsSnapping = false
                        finishSnap()
                    }
                } else {
                    withAnimation(.easeOut(duration: 0.22)) {
                        pullDragOffset = 0
                        isTransitioning = false
                    }
                    pullIsSnapping = false
                    finishSnap()
                }
            }
    }
    
    /// Double-tap gesture for liking facts - works with pull animation
    private func doubleTapGesture(in geometry: GeometryProxy) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onEnded { value in
                guard settings.autoLikeOnDoubleTap else { return }
                // Gate: if user has dragged recently, don't treat it as a tap
                guard !pullHasDragged && pullLastDragDistance < 8 else { return }
                // Only process if it's a tap (very small movement)
                guard abs(value.translation.width) < 10 && abs(value.translation.height) < 10 else { return }

                // Convert location to global (animationSpace is global-ish)
                let globalTap = CGPoint(
                    x: geometry.frame(in: .global).origin.x + value.location.x,
                    y: geometry.frame(in: .global).origin.y + value.location.y
                )

                guard let item = vm.currentItem else { return }
                handleDoubleTap(at: globalTap, in: geometry, item: item)
            }
    }
    
    // MARK: - Content View
    private func contentView(for item: FeedItem?, geometry: GeometryProxy) -> some View {
        let safeAreaTop = max(0, geometry.safeAreaInsets.top)
        let safeAreaBottom = max(0, geometry.safeAreaInsets.bottom)
        let topBarHeight: CGFloat = 60 // Approximate top bar height
        // Bottom bar includes: share/like/save buttons (60pt) + padding (40pt) + bottom row (44pt) = ~144pt
        let bottomBarHeight: CGFloat = 144 // Full bottom bar height including padding
        
        // Ensure all calculations result in positive, finite values
        let totalReservedHeight = safeAreaTop + safeAreaBottom + topBarHeight + bottomBarHeight + 40
        let availableHeight = max(100, geometry.size.height - totalReservedHeight) // Minimum 100 points
        let availableWidth = max(280, min(geometry.size.width - 56, geometry.size.width)) // Ensure positive and bounded
        
        // Calculate boundaries to prevent content from going too far down
        // Top spacer - reduced to move content up
        let topSpacerMin = max(0, safeAreaTop + topBarHeight + 20) // Reduced from 40 to 20 to move content up
        // Bottom spacer - increased to ensure source is not blocked by bottom bar
        let bottomSpacerMin = max(60, safeAreaBottom + bottomBarHeight + 20) // Increased to ensure source visibility
        
        // Calculate space for fact+category+source container
        // STRICT: Reserve exact space needed for all elements
        let baseFontSize = settings.textSize.homeFontSize
        let spacing: CGFloat = 12
        
        // Calculate exact space needed for category row and source status
        var elementsSpace: CGFloat = 0
        
        // Category row space - ALWAYS reserve this space (icon + text + padding)
        elementsSpace += 18 + 4 + 4 // caption font size + top padding + bottom padding
        
        // Source verification status space (if present)
        if currentFactSourceStatus != nil {
            elementsSpace += 16 + 2 + 2 // caption2 font size + top padding + bottom padding
        }
        
        // Add spacing between fact and category row
        elementsSpace += spacing // Spacing between fact and category row
        
        // Calculate maximum height for content area
        // Increased buffer to ensure source is not blocked
        let contentMaxHeight = availableHeight - 20 // Larger buffer to move content up
        let factTextMaxHeight = max(50, contentMaxHeight - elementsSpace)
        
        return VStack(spacing: 0) {
            Spacer(minLength: topSpacerMin)
            
            // Content area - moved up to prevent source from being blocked
            VStack(spacing: spacing) {
            if let item = item {
                    // Fact, category, and source together - must fit within availableHeight
                    VStack(spacing: 8) {
                        // Calculate exact space needed for category row and source status
                        let categoryRowHeight: CGFloat = 18 + 4 // caption font + padding
                        let sourceStatusHeight: CGFloat = currentFactSourceStatus != nil ? 16 + 2 : 0
                        let spacingBetweenElements: CGFloat = 8 // VStack spacing
                        let reservedForCategoryAndSpacing = categoryRowHeight + sourceStatusHeight + spacingBetweenElements
                        
                        // STRICT: Available height for text - must fit within this boundary
                        // Use factTextMaxHeight which already accounts for all reserved space
                        let textAvailableHeight = max(50, factTextMaxHeight - reservedForCategoryAndSpacing)
                        
                        // Text with strict height boundary - will scale down if needed to fit
                        // Simplified structure: direct Text view without nested VStack wrapper
                Group {
                    if settings.textOutlineEnabled {
                Text(item.text)
                            .font(.system(size: baseFontSize, weight: .semibold, design: appState.preferredFontStyle.design))
                    .multilineTextAlignment(.center)
                            .foregroundColor(wallpaperTextColor)
                    .lineSpacing(6)
                            .shadow(color: .black, radius: 0, x: -0.25, y: -0.25)
                            .shadow(color: .black, radius: 0, x: 0.25, y: -0.25)
                            .shadow(color: .black, radius: 0, x: -0.25, y: 0.25)
                            .shadow(color: .black, radius: 0, x: 0.25, y: 0.25)
                            .shadow(color: .black, radius: 0, x: 0, y: -0.25)
                            .shadow(color: .black, radius: 0, x: 0, y: 0.25)
                            .shadow(color: .black, radius: 0, x: -0.25, y: 0)
                            .shadow(color: .black, radius: 0, x: 0.25, y: 0)
                    } else {
                        Text(item.text)
                            .font(.system(size: baseFontSize, weight: .semibold, design: appState.preferredFontStyle.design))
                            .multilineTextAlignment(.center)
                            .foregroundColor(wallpaperTextColor)
                            .lineSpacing(6)
                    }
                }
                    .padding(.horizontal, 28)
                            .frame(width: 280) // Fixed width for stability
                            .frame(maxHeight: textAvailableHeight) // Max height constraint
                            .lineLimit(nil) // Allow unlimited lines for wrapping
                            .minimumScaleFactor(0.3) // More aggressive scaling to ensure text fits
                            // Removed fixedSize and clipped - let SwiftUI handle scaling naturally
                        
                        // Category centered, source "I" icon on right
                        HStack(spacing: 8) {
                            Spacer()
                            
                            // Category icon and name - centered
                            // Try to find category by topicID first, then by category name
                            let category: DynamicCategory? = {
                                // First try by topicID
                                if let topicID = item.topicID,
                                   let cat = DynamicCategoryManager.shared.categories.first(where: { $0.topicID == topicID }) {
                                    return cat
                                }
                                // Fallback: try by category name
                                if let categoryName = item.category,
                                   let cat = DynamicCategoryManager.shared.categories.first(where: { $0.name == categoryName }) {
                                    return cat
                                }
                                return nil
                            }()
                            
                            if let category = category {
                                HStack(spacing: 4) {
                                    Image(systemName: category.iconName)
                                        .font(.caption)
                                    Text(category.name)
                                        .font(.caption)
                                }
                                .foregroundColor(wallpaperTextColor.opacity(0.8))
                            } else if let categoryName = item.category {
                                // Fallback: show icon from DynamicCategoryManager even if category not found
                                let iconName = DynamicCategoryManager.shared.getIconName(for: categoryName)
                                HStack(spacing: 4) {
                                    Image(systemName: iconName)
                                        .font(.caption)
                                    Text(categoryName)
                                        .font(.caption)
                                }
                                .foregroundColor(wallpaperTextColor.opacity(0.8))
                            }
                            
                            Spacer()
                            
                            // Source "I" icon only - on the right, tappable
                            if let sourceURL = item.source, !sourceURL.isEmpty, let url = URL(string: sourceURL) {
                                Button(action: {
                                    #if os(iOS)
                                    UIApplication.shared.open(url)
                                    #endif
                                }) {
                                    Image(systemName: "info.circle")
                                        .font(.caption)
                                        .foregroundColor(wallpaperTextColor.opacity(0.7))
                                }
                            }
                        }
                        .padding(.horizontal, 28)
                        .padding(.top, 4)
                        .frame(width: availableWidth, alignment: .center)
                        
                        // Source verification status - right under category+source row
                        if let sourceStatus = currentFactSourceStatus {
                            HStack(spacing: 4) {
                                Image(systemName: sourceStatus == "verified" ? "checkmark.seal.fill" : "exclamationmark.triangle")
                                    .font(.caption2)
                                Text(sourceStatus == "verified" ? "Verified Source" : "Source Pending")
                                    .font(.caption2)
                            }
                            .foregroundColor(sourceStatus == "verified" ? .green : .orange)
                        .padding(.top, 2)
                }
                    }
                    .frame(maxHeight: factTextMaxHeight) // STRICT: Entire container cannot exceed this
                    .layoutPriority(1)
                    
            } else {
                    let loadingFontSize = 24.0 * appState.textSizeScale
                Text("Loading…")
                        .font(.system(size: loadingFontSize, weight: .semibold, design: appState.preferredFontStyle.design))
                        .foregroundColor(wallpaperTextColor.opacity(0.7))
                    .padding(.horizontal, 28)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .frame(maxHeight: contentMaxHeight) // Content area constraint
            .layoutPriority(1)
            
            // Increased spacing to ensure source and category row are not blocked by bottom bar
            Spacer(minLength: bottomSpacerMin) // Minimum clearance from bottom bar buttons
        }
        .frame(width: max(0, geometry.size.width), height: max(0, geometry.size.height), alignment: .center)
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack(alignment: .center) {
            // Top-left Edit button
            RoundedSquareButton(systemName: "square.and.pencil") {
                router.push(.edit)
            }
            .accessibilityLabel("Edit")
            .padding(.leading, 16)
            
            Spacer()
            
            // Top-right Crown button
        RoundedSquareButton(systemName: "crown") {
            router.push(.premium)
        }
        .accessibilityLabel("Premium / Featured")
            .padding(.trailing, 16)
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }
    
    // MARK: - Bottom Bar
    private func bottomBar(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            // Bottom-center Share + Like row
            bottomCenterRow(geometry: geometry)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.bottom, 40) // Space between share/like/save and bottom row
            
            // Bottom row: General, Themes, Profile - positioned at bottom of screen
            HStack(alignment: .center) {
                // Bottom-left General button
                bottomLeftGeneral
                    .padding(.leading, 16)
                
                Spacer()
                
                // Bottom-right Themes + Profile buttons
                bottomRightActions
                    .padding(.trailing, 16)
            }
            .frame(maxWidth: .infinity, alignment: .bottom)
        }
        .frame(maxWidth: .infinity, alignment: .bottom)
    }

    private var bottomLeftGeneral: some View {
        ZStack(alignment: .topTrailing) {
            Button {
                appState.markNewPillAsClicked("general")
                router.push(.generalExplore)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.grid.2x2")
                    Text("General")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(AppTheme.surface, in: Capsule())
            }
            .buttonStyle(.plain)
            if !appState.clickedNewPillIDs.contains("general") {
                NewBadge()
                    .offset(y: -14)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(appState.clickedNewPillIDs.contains("general") ? "General" : "General. New")
    }

    private var bottomRightActions: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .topTrailing) {
                RoundedSquareButton(systemName: "paintbrush.fill") {
                    appState.markNewPillAsClicked("themes")
                    router.push(.appearance)
                }
                if !appState.clickedNewPillIDs.contains("themes") {
                    NewBadge()
                        .offset(y: -14)
                }
            }
            ZStack(alignment: .topTrailing) {
                Button {
                    appState.markNewPillAsClicked("profile")
                    router.push(.profile)
                } label: {
                    Image(systemName: "person")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(width: 52, height: 52)
                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall, style: .continuous))
                }
                .buttonStyle(.plain)
                .shadow(color: AppTheme.shadowColor, radius: AppTheme.shadowRadius, x: AppTheme.shadowOffset.width, y: AppTheme.shadowOffset.height)
                if !appState.clickedNewPillIDs.contains("profile") {
                    NewBadge()
                        .offset(y: -14)
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func bottomCenterRow(geometry: GeometryProxy) -> some View {
        HStack(spacing: 40) {
            Button {
                handleShare()
            } label: {
                IconCircle(systemName: "square.and.arrow.up")
            }
            .accessibilityLabel("Share")
            .disabled(isRenderingShareImage)

            Button {
                if let item = vm.currentItem {
                    let wasLiked = appState.isLiked(id: item.id)
                    let wasFirstLike = appState.likedFactIDs.isEmpty
                    
                    // Toggle like state
                        appState.toggleLike(factID: item.id)
                    let isNowLiked = appState.isLiked(id: item.id)
                    
                    // Haptic feedback
                    if settings.hapticsEnabled {
                        Haptics.light()
                    }
                    
                    // Only animate if we're liking (not unliking)
                    if isNowLiked && !wasLiked {
                        handleLikeAnimation(in: geometry)
                    } else if !isNowLiked && wasLiked {
                        // Subtle shrink when unliking
                        withAnimation(.easeOut(duration: 0.2)) {
                            heartButtonScale = 0.9
                        }
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
                            withAnimation(.easeOut(duration: 0.2)) {
                                heartButtonScale = 1.0
                            }
                        }
                    }
                    
                    if wasFirstLike && appState.likedFactIDs.count == 1 && supabase.sessionUserID == nil {
                        appState.triggerSyncBannerIfEligible()
                    }
                }
            } label: {
                let liked = vm.currentItem.map { appState.isLiked(id: $0.id) } ?? false
                IconCircle(systemName: liked ? "heart.fill" : "heart")
                    .foregroundColor(liked ? AppTheme.accent : AppTheme.textPrimary)
                    .scaleEffect(heartButtonScale)
                    .background(
                        GeometryReader { buttonGeo in
                            Color.clear
                                .preference(
                                    key: LikeButtonPositionKey.self,
                                    value: CGPoint(
                                        x: buttonGeo.frame(in: .named("animationSpace")).midX,
                                        y: buttonGeo.frame(in: .named("animationSpace")).midY
                                    )
                                )
                        }
                    )
            }
            .accessibilityLabel((vm.currentItem.map { appState.isLiked(id: $0.id) } ?? false) ? "Unlike" : "Like")
            .id("\(vm.currentItem?.id ?? "")-\(appState.likedFactIDs.contains(vm.currentItem?.id ?? "") ? "liked" : "unliked")")
            .onPreferenceChange(LikeButtonPositionKey.self) { position in
                likeButtonPosition = position
            }
            
            Button {
                if vm.currentItem != nil {
                    if appState.isPremium {
                        showSaveToCollectionSheet = true
                    } else {
                        router.showPremiumSheet = true
                    }
                }
            } label: {
                let isSaved = vm.currentItem.map { appState.collectionCount(for: $0.id) > 0 } ?? false
                IconCircle(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    .foregroundStyle(isSaved ? Theme.forestGreen : .primary)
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
        .sheet(isPresented: $showSharePreviewSheet, onDismiss: {
            if shareSheetPendingAfterPreviewDismiss {
                shareSheetPendingAfterPreviewDismiss = false
                DispatchQueue.main.async { showShareSheet = true }
            }
        }) {
            if let image = sharePreviewImage {
                ShareImagePreviewSheet(image: image) {
                    shareItems = [image, shareText]
                    shareSheetPendingAfterPreviewDismiss = true
                }
            }
        }
        .sheet(isPresented: $showShareSheet, onDismiss: {
            if LocalPersistence.loadBool(key: LocalKeys.hasShownFirstShareHint) != true {
                LocalPersistence.saveBool(true, key: LocalKeys.hasShownFirstShareHint)
                showFirstShareHintAlert = true
            }
        }) {
            ShareSheet(items: shareItems)
        }
        .alert("Sharing is fixed", isPresented: $showFirstShareHintAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Try again next time you share.")
        }
        .sheet(isPresented: $showFlagFactSheet) {
            if let factID = vm.currentItem?.id, let factUUID = UUID(uuidString: factID) {
                FlagFactSheet(factId: factUUID)
            }
        }
        .alert("Screenshot captured. Share this fact?", isPresented: $showScreenshotPrompt) {
            Button("Share") {
                if let image = screenshotShareImage {
                    sharePreviewImage = image
                    showSharePreviewSheet = true
                }
                screenshotShareImage = nil
            }
            Button("Not now", role: .cancel) {
                screenshotShareImage = nil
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
    
    /// Gets the text color for the current wallpaper theme
    private var wallpaperTextColor: Color {
        // Find the wallpaper theme by asset name
        if let theme = WallpaperCatalog.all.first(where: { $0.assetName == appState.selectedWallpaper }) {
            return theme.textColor
        }
        // Fallback to white if wallpaper not found
        return .white
    }
    
    private func loadSourceStatus(factId: String) async {
        // This would load from FactRow if we had it cached
        // For now, we'll set it to nil and it can be enhanced later
        await MainActor.run {
            currentFactSourceStatus = nil
        }
    }

    private func wallpaperImageAvailable(name: String) -> Bool {
        #if canImport(UIKit)
        let image = UIImage(named: name)
        if image == nil {
            print("⚠️ Wallpaper image not found in HomeFeedView: \(name)")
        }
        return image != nil
        #elseif canImport(AppKit)
        return NSImage(named: name) != nil
        #else
        return false
        #endif
    }

    private var shareText: String {
        if let item = vm.currentItem {
                return item.text
        } else {
            return ""
        }
    }

    private func nextItem() {
        vm.next()
        if let item = vm.currentItem {
            appState.pushRecent(factID: item.id)
        }
        handleStreakUpdate()
    }
    
    private func previousItem() {
        vm.previous()
        if let item = vm.currentItem {
            appState.pushRecent(factID: item.id)
        }
        handleStreakUpdate()
    }
    
    // MARK: - Streak Celebration
    
    private func handleStreakUpdate() {
        let result = appState.markTodayStreakCompleted()
        
        switch result {
        case .none:
            // Already completed today, no celebration
            break
        case .started(let newCount):
            // Streak started - show celebration
            appState.activeStreakCelebration = StreakCelebration(
                type: .started,
                count: newCount,
                timestamp: Date()
            )
            // Small delay to ensure UI updates
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
                showStreakCelebration = true
            }
            print("🔥 Streak started! Count: \(newCount)")
        case .continued(let newCount):
            // Streak continued - show celebration
            appState.activeStreakCelebration = StreakCelebration(
                type: .continued,
                count: newCount,
                timestamp: Date()
            )
            // Small delay to ensure UI updates
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
                showStreakCelebration = true
            }
            print("🔥 Streak continued! Count: \(newCount)")
        }
    }
    
    // MARK: - Share Image
    
    private func handleShare() {
        guard let item = vm.currentItem else { return }
        
        isRenderingShareImage = true
        
        // Generate share image on background thread
        Task { @MainActor in
            let source = item.source
            let shareImage = ShareRenderer.renderShareImage(
                quote: item.text,
                source: settings.showSourceLabels ? source : nil,
                categoryTitle: item.category,
                backgroundImageName: appState.selectedWallpaper,
                includeBackground: true,
                showWatermark: appState.isPremium ? settings.showWatermarkOnShare : true,
                textSize: settings.textSize.homeFontSize
            )
            
            isRenderingShareImage = false
            sharePreviewImage = shareImage
            showSharePreviewSheet = true
        }
    }
    
    // MARK: - Screenshot Detection
    
    private func handleScreenshot() {
        // Debounce: only process if we're on the home screen and have a current item
        guard vm.currentItem != nil else { return }
        
        // Debounce multiple notifications (wait 0.5 seconds)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
            // Double-check we still have a current item
            guard let item = vm.currentItem else { return }
            
            // Don't show if share sheet is already open
            guard !showShareSheet else { return }
            
            // Generate share image
            isRenderingShareImage = true
            
            let source = item.source
            let shareImage = ShareRenderer.renderShareImage(
                quote: item.text,
                source: settings.showSourceLabels ? source : nil,
                categoryTitle: item.category,
                backgroundImageName: appState.selectedWallpaper,
                includeBackground: true,
                showWatermark: appState.isPremium ? settings.showWatermarkOnShare : true,
                textSize: settings.textSize.homeFontSize
            )
            
            isRenderingShareImage = false
            screenshotShareImage = shareImage
            showScreenshotPrompt = true
        }
    }
    
    // MARK: - Like Animation
    
    /// Handles double-tap gesture with location tracking
    private func handleDoubleTap(at location: CGPoint, in geometry: GeometryProxy, item: FeedItem) {
        let now = Date()
        let tapLocation = location
        
        // Check if this is a double tap (within 0.4 seconds and similar location)
        if let lastTime = lastTapTime,
           let lastLocation = lastTapLocation,
           now.timeIntervalSince(lastTime) < 0.4,
           abs(tapLocation.x - lastLocation.x) < 50,
           abs(tapLocation.y - lastLocation.y) < 50 {
            // This is a double tap!
            // Check if item is already liked before toggling
            let wasLiked = appState.isLiked(id: item.id)
            
            // Toggle like
            appState.toggleLike(factID: item.id)
            
            // Check if we're adding a like (not removing)
            let isNowLiked = appState.isLiked(id: item.id)
            
            // Only show animation when adding a like (not removing)
            if isNowLiked && !wasLiked {
                // Convert location to the animation coordinate space
                let animationLocation = CGPoint(
                    x: tapLocation.x,
                    y: tapLocation.y
                )
                
                // Create animation at tap location
                createLikeAnimation(at: animationLocation, animateButton: false)
                
                // Haptic feedback
                if settings.hapticsEnabled {
                    Haptics.success()
                }
            } else if !isNowLiked && wasLiked {
                // Just haptic feedback when unliking (no animation)
                if settings.hapticsEnabled {
                    Haptics.light()
                }
            }
            
            // Reset tap tracking
            lastTapTime = nil
            lastTapLocation = nil
        } else {
            // First tap - record it
            lastTapTime = now
            lastTapLocation = tapLocation
            
            // Clear after timeout
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
                if lastTapTime == now {
                    lastTapTime = nil
                    lastTapLocation = nil
                }
            }
        }
    }
    
    /// Creates like animation at a specific position
    private func createLikeAnimation(at position: CGPoint, animateButton: Bool = true) {
        // Haptic feedback
        if appState.hapticsEnabled {
            #if canImport(UIKit)
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            #endif
        }
        
        // Create 7-10 hearts with random offsets
        let heartCount = Int.random(in: 7...10)
        var newBursts: [LikeBurst] = []
        for _ in 0..<heartCount {
            newBursts.append(LikeBurst(startPosition: position))
        }
        
        // Add bursts
        likeBursts.append(contentsOf: newBursts)
        
        // Remove bursts after animation completes
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_100_000_000) // 1.1 seconds
            likeBursts.removeAll { burst in
                newBursts.contains { $0.id == burst.id }
            }
        }
        
        // Animate heart button bounce (only if requested)
        if animateButton {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                heartButtonScale = 1.35
            }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 150_000_000) // 0.15 seconds
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    heartButtonScale = 1.0
                }
            }
        }
    }
    
    private func handleLikeAnimation(in geometry: GeometryProxy) {
        // Use the tracked button position if available, otherwise calculate
        let buttonPosition: CGPoint
        if let trackedPosition = likeButtonPosition {
            buttonPosition = trackedPosition
        } else {
            // Fallback calculation
            let bottomPadding = max(24, geometry.safeAreaInsets.bottom + 24)
            let bottomBarY = geometry.size.height - bottomPadding
            let shareLikeRowY = bottomBarY - 16 - 52
            let centerX = geometry.size.width / 2
            let heartButtonX = centerX
            let heartButtonY = shareLikeRowY + 26
            buttonPosition = CGPoint(x: heartButtonX, y: heartButtonY)
        }
        
        createLikeAnimation(at: buttonPosition, animateButton: true)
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
                .foregroundColor(AppTheme.textPrimary)
                .frame(width: 52, height: 52)
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall, style: .continuous))
        }
        .buttonStyle(.plain)
        .shadow(color: AppTheme.shadowColor, radius: AppTheme.shadowRadius, x: AppTheme.shadowOffset.width, y: AppTheme.shadowOffset.height)
    }
}

// MARK: - Preference Key for Like Button Position

struct LikeButtonPositionKey: PreferenceKey {
    static var defaultValue: CGPoint = .zero
    static func reduce(value: inout CGPoint, nextValue: () -> CGPoint) {
        value = nextValue()
    }
}

fileprivate struct IconCircle: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 20, weight: .semibold))
            .foregroundColor(AppTheme.textPrimary)
            .frame(width: 52, height: 52)
            .background(AppTheme.surface, in: Circle())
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
