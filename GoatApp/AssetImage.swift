import SwiftUI

/// Safe asset image loader that gracefully shows a placeholder if the image is missing.
struct AssetImage: View {
    let name: String
    var placeholderSystemName: String = "photo"
    var body: some View {
        Group {
            if UIImage(named: name) != nil {
                Image(name)
                    .resizable()
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.35))
                    Image(systemName: placeholderSystemName)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.45))
                }
            }
        }
        .accessibilityLabel(Text(name))
        .contentShape(Rectangle())
    }
}
