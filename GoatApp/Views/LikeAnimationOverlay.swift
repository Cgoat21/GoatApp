import SwiftUI

/// Model for a single floating heart burst
struct LikeBurst: Identifiable {
    let id = UUID()
    let startPosition: CGPoint
    let randomOffset: CGSize
    let randomRotation: Double
    let randomDelay: Double
    
    init(startPosition: CGPoint) {
        self.startPosition = startPosition
        // Random horizontal offset: -40 to +40 (bigger spread)
        self.randomOffset = CGSize(
            width: CGFloat.random(in: -40...40),
            height: CGFloat.random(in: -160...(-100)) // Upward drift (bigger)
        )
        // Random rotation: -20 to +20 degrees
        self.randomRotation = Double.random(in: -20...20)
        // Random delay: 0 to 0.15 seconds for staggered effect
        self.randomDelay = Double.random(in: 0...0.15)
    }
}

/// Overlay view that renders floating heart animations
struct LikeAnimationOverlay: View {
    let bursts: [LikeBurst]
    
    var body: some View {
        ZStack {
            ForEach(bursts) { burst in
                FloatingHeart(burst: burst)
            }
        }
        .allowsHitTesting(false) // Don't intercept touches
    }
}

/// Individual floating heart animation
private struct FloatingHeart: View {
    let burst: LikeBurst
    @State private var scale: CGFloat = 0.0
    @State private var opacity: Double = 1.0
    @State private var position: CGPoint
    @State private var rotation: Double = 0
    
    init(burst: LikeBurst) {
        self.burst = burst
        _position = State(initialValue: burst.startPosition)
    }
    
    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 44))
            .foregroundColor(AppTheme.accent)
            .opacity(opacity)
            .scaleEffect(scale)
            .rotationEffect(.degrees(rotation))
            .position(position)
            .onAppear {
                // Staggered start
                DispatchQueue.main.asyncAfter(deadline: .now() + burst.randomDelay) {
                    // Scale in animation (bigger)
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        scale = 1.5
                    }
                    
                    // After scale in, start floating animation
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.easeOut(duration: 0.9)) {
                            position = CGPoint(
                                x: burst.startPosition.x + burst.randomOffset.width,
                                y: burst.startPosition.y + burst.randomOffset.height
                            )
                            rotation = burst.randomRotation
                            scale = 0.4
                            opacity = 0
                        }
                    }
                }
            }
    }
}

