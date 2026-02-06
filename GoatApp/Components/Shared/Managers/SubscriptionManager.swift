//
//  SubscriptionManager.swift
//  GoatApp
//
//  RevenueCat subscription management
//

import Foundation
import Combine
import RevenueCat
#if canImport(UIKit)
import UIKit
#endif

/// Manages premium subscription state via RevenueCat.
/// Updates AppState.isPremium when entitlement status changes.
@MainActor
public final class SubscriptionManager: NSObject, ObservableObject {
    public static let shared = SubscriptionManager()

    /// RevenueCat entitlement ID for Curiosity Pro (primary)
    public static let curiosityProEntitlementID = "curiosity_pro"

    /// Entitlement ID for presentPaywallIfNeeded. Must match your RevenueCat dashboard.
    /// If purchases don't grant premium, change this to match your dashboard (e.g. "premium").
    public static let paywallEntitlementID = "curiosity_pro"

    /// All entitlement IDs that grant premium (checked in order)
    private static let premiumEntitlementIDs = ["curiosity_pro", "premium", "pro"]

    /// Cached premium status, updated from CustomerInfo
    @Published public private(set) var isPremium: Bool = false

    /// Callback to update AppState when premium status changes
    private var onPremiumStatusChanged: ((Bool) -> Void)?

    private override init() {
        super.init()
    }

    // MARK: - Configuration

    /// Configure RevenueCat. Call as early as possible at app launch (before any RevenueCat UI).
    /// - Parameter appState: Optional AppState to sync isPremium updates (can be set later via setAppState)
    public func configure(appState: AppState? = nil) {
        let apiKey = Bundle.main.object(forInfoDictionaryKey: "REVENUECAT_API_KEY") as? String ?? ""
        guard !apiKey.isEmpty else {
            print("⚠️ SubscriptionManager: REVENUECAT_API_KEY not found in Info.plist")
            return
        }

        #if DEBUG
        Purchases.logLevel = .debug
        #endif

        // Use Supabase user ID if signed in for cross-device restore
        let appUserID = SupabaseService.shared.sessionUserID?.uuidString

        Purchases.configure(withAPIKey: apiKey, appUserID: appUserID)
        Purchases.shared.delegate = self

        onPremiumStatusChanged = { [weak appState] premium in
            appState?.setPremiumFromSubscription(premium)
        }

        Task {
            await checkSubscriptionStatus()
        }
    }

    /// Attach AppState for premium sync. Call after AppState is available (e.g. in onAppear).
    /// Re-checks subscription status so AppState gets the current premium state (handles case where check completed before AppState was attached).
    public func setAppState(_ appState: AppState?) {
        onPremiumStatusChanged = { [weak appState] premium in
            appState?.setPremiumFromSubscription(premium)
        }
        Task {
            await checkSubscriptionStatus()
            await MainActor.run { onPremiumStatusChanged?(isPremium) }
        }
    }

    // MARK: - Subscription Status

    /// Fetch current subscription status from RevenueCat
    public func checkSubscriptionStatus() async {
        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            updatePremiumFromCustomerInfo(customerInfo)
        } catch {
            print("⚠️ SubscriptionManager: Failed to fetch customer info: \(error)")
        }
    }

    /// Update premium status immediately from CustomerInfo (e.g. from purchase/restore callbacks).
    /// Use this for instant UI updates when RevenueCat delivers customerInfo directly.
    public func updateFromCustomerInfo(_ customerInfo: CustomerInfo) {
        updatePremiumFromCustomerInfo(customerInfo)
    }

    private func updatePremiumFromCustomerInfo(_ customerInfo: CustomerInfo) {
        #if DEBUG
        let allEntitlements = customerInfo.entitlements.all.map { "\($0.key)=\($0.value.isActive)" }
        print("📋 SubscriptionManager: Entitlements in CustomerInfo: \(allEntitlements)")
        print("📋 SubscriptionManager: Checking premium IDs \(Self.premiumEntitlementIDs)")
        #endif
        let premium = Self.isCuriosityPro(customerInfo: customerInfo)
        if isPremium != premium {
            isPremium = premium
            onPremiumStatusChanged?(premium)
            #if DEBUG
            print("✅ SubscriptionManager: Premium status updated -> \(premium)")
            #endif
        } else {
            #if DEBUG
            print("📋 SubscriptionManager: Premium unchanged (still \(premium)), entitlements may not match")
            #endif
        }
    }

    /// Check if customer has Curiosity Pro (or any premium) entitlement
    public static func isCuriosityPro(customerInfo: CustomerInfo) -> Bool {
        for id in premiumEntitlementIDs {
            if customerInfo.entitlements[id]?.isActive == true {
                return true
            }
        }
        return false
    }

    /// Get the current offering for manual paywall presentation
    public func getCurrentOffering() async throws -> Offering? {
        let offerings = try await Purchases.shared.offerings()
        return offerings.current
    }

    // MARK: - Purchase

    /// Get the default offering's packages for display
    public func availablePackages() async -> [Package] {
        do {
            let offerings = try await Purchases.shared.offerings()
            return offerings.current?.availablePackages ?? []
        } catch {
            print("⚠️ SubscriptionManager: Failed to fetch offerings: \(error)")
            return []
        }
    }

    /// Purchase a package (e.g. monthly, annual with trial)
    public func purchase(package: Package) async throws {
        let result = try await Purchases.shared.purchase(package: package)
        if !result.userCancelled {
            updatePremiumFromCustomerInfo(result.customerInfo)
            onPremiumStatusChanged?(isPremium)
        }
    }

    // MARK: - Restore

    /// Restore previous purchases
    public func restorePurchases() async throws {
        let customerInfo = try await Purchases.shared.restorePurchases()
        updatePremiumFromCustomerInfo(customerInfo)
        onPremiumStatusChanged?(isPremium)
    }

    // MARK: - Manage Subscriptions

    /// Present system subscription management (iOS 15.0+)
    public func showManageSubscriptions() {
        #if os(iOS)
        if #available(iOS 15.0, *) {
            Task {
                do {
                    try await Purchases.shared.showManageSubscriptions()
                } catch {
                    // Fallback to Apple's subscription URL
                    if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                        await MainActor.run {
                            UIApplication.shared.open(url)
                        }
                    }
                }
            }
        } else if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            UIApplication.shared.open(url)
        }
        #endif
    }
}

// MARK: - PurchasesDelegate

extension SubscriptionManager: PurchasesDelegate {
    nonisolated public func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        Task { @MainActor in
            updatePremiumFromCustomerInfo(customerInfo)
            onPremiumStatusChanged?(isPremium)
        }
    }
}
