import SwiftUI
import UIKit

/// SwiftUI wrapper for UIActivityViewController
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    let excludedActivityTypes: [UIActivity.ActivityType]?
    
    init(items: [Any], excludedActivityTypes: [UIActivity.ActivityType]? = nil) {
        self.items = items
        self.excludedActivityTypes = excludedActivityTypes
    }
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        
        if let excluded = excludedActivityTypes {
            controller.excludedActivityTypes = excluded
        }
        
        // Configure for iPad (popover presentation)
        if let popover = controller.popoverPresentationController {
            // Get window scene for modern API
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                popover.sourceView = window.rootViewController?.view
                let screen = windowScene.screen
                popover.sourceRect = CGRect(x: screen.bounds.width / 2, y: screen.bounds.height / 2, width: 0, height: 0)
            } else {
                // Fallback for older iOS versions
                popover.sourceView = nil
                popover.sourceRect = .zero
            }
            popover.permittedArrowDirections = []
        }
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}

