import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Pill-shaped search bar component
struct SearchBarView: View {
    @Binding var text: String
    let placeholder: String
    let onSearch: (() -> Void)?
    
    init(
        text: Binding<String>,
        placeholder: String = "Search...",
        onSearch: (() -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.onSearch = onSearch
    }
    
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            // Search icon
            Image("ic_search")
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: 20, height: 20)
                .foregroundColor(Theme.Colors.textSecondary)
            
            // Text field
            TextField(placeholder, text: $text)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.textPrimary)
                .onSubmit {
                    onSearch?()
                }
            
            // Clear button
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm + 2)
        .background(
            Capsule()
                .fill(Theme.Colors.surface)
                .overlay(
                    Capsule()
                        .stroke(Theme.Colors.border, lineWidth: 1)
                )
        )
        .shadow(
            color: Theme.Shadow.soft.color,
            radius: Theme.Shadow.soft.radius,
            x: Theme.Shadow.soft.offset.width,
            y: Theme.Shadow.soft.offset.height
        )
    }
}

