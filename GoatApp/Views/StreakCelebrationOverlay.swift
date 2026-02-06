import SwiftUI
import UIKit

/// Model for streak celebration state
struct StreakCelebration: Identifiable {
    let id = UUID()
    let type: StreakType
    let count: Int
    let timestamp: Date
    
    enum StreakType {
        case started
        case continued
    }
}

/// Result of marking streak completion
enum StreakUpdateResult {
    case none
    case started(newCount: Int)
    case continued(newCount: Int)
}

/// Overlay view that shows streak celebration
struct StreakCelebrationOverlay: View {
    let celebration: StreakCelebration
    @Binding var isPresented: Bool
    @State private var isAnimating = false
    @State private var sparkles: [Sparkle] = []
    
    var body: some View {
        ZStack {
            // Semi-transparent background (doesn't block taps)
            Color.black.opacity(0.0)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            
            // Celebration card
            VStack(spacing: 12) {
                // Flame icon with count
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    AppTheme.accent.opacity(0.2),
                                    AppTheme.accent.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                    
                    VStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 32))
                            .foregroundColor(AppTheme.accent)
                        
                        Text("\(celebration.count)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(AppTheme.accent)
                    }
                }
                .scaleEffect(isAnimating ? 1.0 : 0.5)
                .opacity(isAnimating ? 1.0 : 0.0)
                
                // Title
                Text(celebration.type == .started ? "Streak started!" : "Streak continued!")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .opacity(isAnimating ? 1.0 : 0.0)
                    .offset(y: isAnimating ? 0 : -10)
                
                // Subtitle
                Text(celebration.type == .started ? "Day 1" : "You're on a \(celebration.count) day streak")
                    .font(.system(size: 16))
                    .foregroundColor(AppTheme.textSecondary)
                    .opacity(isAnimating ? 1.0 : 0.0)
                    .offset(y: isAnimating ? 0 : -10)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusLarge)
                    .fill(AppTheme.surface)
                    .shadow(color: AppTheme.shadowColor, radius: AppTheme.shadowRadius * 2, x: 0, y: AppTheme.shadowOffset.height * 2)
            )
            .offset(y: isAnimating ? 0 : -50)
            .scaleEffect(isAnimating ? 1.0 : 0.8)
            
            // Sparkles
            ForEach(sparkles) { sparkle in
                Circle()
                    .fill(AppTheme.accent.opacity(0.6))
                    .frame(width: sparkle.size, height: sparkle.size)
                    .position(sparkle.position)
                    .opacity(sparkle.opacity)
            }
        }
        .allowsHitTesting(false) // Don't block taps
        .onAppear {
            // Create sparkles
            createSparkles()
            
            // Small delay to ensure view is fully laid out
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                // Animate in
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    isAnimating = true
                }
                
                // Animate sparkles
                animateSparkles()
                
                // Auto dismiss
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        isAnimating = false
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        isPresented = false
                    }
                }
            }
        }
    }
    
    private func createSparkles() {
        // Get screen bounds using modern API
        let screenBounds: CGRect
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            screenBounds = windowScene.screen.bounds
        } else {
            // Fallback for older iOS versions
            screenBounds = CGRect(x: 0, y: 0, width: 375, height: 812) // Default iPhone size
        }
        
        let centerX = screenBounds.width / 2
        let centerY = screenBounds.height / 3 // Card position
        
        // Create 8-12 sparkles around the card
        let sparkleCount = Int.random(in: 8...12)
        for i in 0..<sparkleCount {
            let angle = Double(i) * (2 * .pi / Double(sparkleCount))
            let distance: CGFloat = 60 + CGFloat.random(in: -20...20)
            let x = centerX + cos(angle) * distance
            let y = centerY + sin(angle) * distance
            
            sparkles.append(Sparkle(
                id: UUID(),
                position: CGPoint(x: centerX, y: centerY),
                targetPosition: CGPoint(x: x, y: y),
                size: CGFloat.random(in: 4...8),
                opacity: 1.0
            ))
        }
    }
    
    private func animateSparkles() {
        for i in 0..<sparkles.count {
            let sparkleId = sparkles[i].id
            let targetPos = sparkles[i].targetPosition
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.05) {
                if let index = sparkles.firstIndex(where: { $0.id == sparkleId }) {
                    withAnimation(.easeOut(duration: 0.6)) {
                        sparkles[index].position = targetPos
                        sparkles[index].opacity = 0.0
                    }
                }
            }
        }
    }
}

/// Individual sparkle particle
private struct Sparkle: Identifiable {
    let id: UUID
    var position: CGPoint
    let targetPosition: CGPoint
    let size: CGFloat
    var opacity: Double
}

