//
//  PaywallView.swift
//  GoatApp
//
//  Presents RevenueCat Paywall for Curiosity Pro
//

import SwiftUI
import RevenueCatUI

/// Presents RevenueCat's built-in Paywall for Curiosity Pro.
/// Used when user explicitly taps "Upgrade" or "Unlock Premium".
/// When embedded in onboarding, pass onDismissForOnboarding to complete onboarding on dismiss/purchase.
struct PaywallView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState

    /// When set (e.g. onboarding), called on dismiss, purchase, or restore instead of closing a sheet.
    var onDismissForOnboarding: (() -> Void)? = nil

    var body: some View {
        RevenueCatUI.PaywallView(displayCloseButton: true)
            .onPurchaseCompleted { customerInfo in
                Task { @MainActor in
                    SubscriptionManager.shared.updateFromCustomerInfo(customerInfo)
                    if let callback = onDismissForOnboarding {
                        callback()
                    } else {
                        router.showPremiumSheet = false
                    }
                }
            }
            .onRestoreCompleted { customerInfo in
                Task { @MainActor in
                    SubscriptionManager.shared.updateFromCustomerInfo(customerInfo)
                    if let callback = onDismissForOnboarding {
                        callback()
                    } else if appState.isPremium {
                        router.showPremiumSheet = false
                    }
                }
            }
            .onRequestedDismissal {
                if let callback = onDismissForOnboarding {
                    callback()
                } else {
                    router.showPremiumSheet = false
                }
            }
    }
}
