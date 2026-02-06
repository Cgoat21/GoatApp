import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct HelpView: View {
    @EnvironmentObject private var router: Router
    
    var body: some View {
        ZStack {
            // Background
            AppBackground()
            
            // Content
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // FAQ Section
                    helpSection(title: "FREQUENTLY ASKED QUESTIONS") {
                        faqItem(
                            question: "How do I select content preferences?",
                            answer: "Go to Settings > Content preferences to choose which categories you'd like to see in your feed. Select your favorite topics, or leave them all selected to see content from all categories."
                        )
                        
                        faqItem(
                            question: "How do I sync across devices?",
                            answer: "Sign in with Apple in Settings > Account. Once signed in, your preferences, liked facts, and collections will automatically sync across all your devices."
                        )
                        
                        faqItem(
                            question: "How do I manage my premium subscription?",
                            answer: "Go to Settings > Manage subscription to view or cancel your subscription through your Apple ID account settings."
                        )
                        
                        faqItem(
                            question: "What does Premium include?",
                            answer: "Premium unlocks all categories, removes ads, and gives you access to exclusive premium-only content and features."
                        )
                        
                        faqItem(
                            question: "How do I report a problem?",
                            answer: "If you're experiencing issues, please contact our support team using the contact information below. We'll be happy to help!"
                        )
                    }
                    
                    // Contact Section
                    helpSection(title: "CONTACT & SUPPORT") {
                        contactCard(
                            icon: "envelope.fill",
                            title: "Email Support",
                            description: "For questions, feedback, or technical support",
                            action: {
                                if let url = URL(string: "mailto:support@goatapp.com") {
                                    #if os(iOS)
                                    UIApplication.shared.open(url)
                                    #endif
                                }
                            }
                        )
                        
                        contactCard(
                            icon: "globe",
                            title: "Visit Our Website",
                            description: "Learn more about GoatApp and find additional resources",
                            action: {
                                if let url = URL(string: "https://www.goatapp.com") {
                                    #if os(iOS)
                                    UIApplication.shared.open(url)
                                    #endif
                                }
                            }
                        )
                    }
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Help")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
    
    // MARK: - Helper Views
    
    private func helpSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .textCase(.uppercase)
                .tracking(0.5)
            
            VStack(spacing: 8) {
                content()
            }
        }
    }
    
    private func faqItem(question: String, answer: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(question)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25))
            
            Text(answer)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25).opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
    
    private func contactCard(icon: String, title: String, description: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25))
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25))
                    
                    Text(description)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25).opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.25).opacity(0.6))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}
