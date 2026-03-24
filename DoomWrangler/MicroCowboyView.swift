import SwiftUI

/// A compact view showing the 8x8 cowboy animations
/// Designed for small displays and notifications
@MainActor
struct MicroCowboyView: View {
    @State private var currentFrameIndex: Int = 0
    @State private var timer: Timer? = nil
    @State private var verticalOffset: CGFloat = 0
    @State private var scale: CGFloat = 1.0
    
    let frameRate: Double
    let pixelSize: CGFloat
    let isAnimating: Bool
    let includeBouncingEffect: Bool
    
    init(
        pixelSize: CGFloat = 6, 
        frameRate: Double = 0.2, 
        isAnimating: Bool = true,
        includeBouncingEffect: Bool = true
    ) {
        self.pixelSize = pixelSize
        self.frameRate = frameRate
        self.isAnimating = isAnimating
        self.includeBouncingEffect = includeBouncingEffect
    }
    
    var body: some View {
        PixelArtView(
            pixelGrid: PixelGrid.cowboy8x8Sequence[currentFrameIndex],
            pixelSize: pixelSize
        )
        .frame(width: 8 * pixelSize, height: 8 * pixelSize)
        .offset(y: verticalOffset)
        .scaleEffect(scale)
        .onAppear {
            if isAnimating {
                startAnimation()
            }
            
            // Initialize bouncing effect if enabled
            if includeBouncingEffect {
                startBouncingEffect()
            }
        }
        .onDisappear {
            stopAnimation()
        }
        .withErrorHandling(context: "MicroCowboyView")
    }
    
    private func startAnimation() {
        ErrorHandler.shared.log("Starting 8x8 cowboy animation", level: .debug)
        stopAnimation() // Ensure no duplicate timers
        
        timer = Timer.scheduledTimer(withTimeInterval: frameRate, repeats: true) { _ in
            Task { @MainActor in
                // Use withAnimation with easeInOut for smoother transitions
                withAnimation(.easeInOut(duration: min(self.frameRate * 0.7, 0.15))) {
                    self.currentFrameIndex = (self.currentFrameIndex + 1) % PixelGrid.cowboy8x8Sequence.count
                    
                    // Add a small scale effect when it's the celebrating frame
                    if PixelGrid.cowboy8x8Sequence[self.currentFrameIndex] == PixelGrid.cowboy8x8_celebrating {
                        self.scale = 1.1
                    } else {
                        self.scale = 1.0
                    }
                }
            }
        }
    }
    
    private func startBouncingEffect() {
        // Create a subtle bouncing animation with improved timing
        withAnimation(
            .easeInOut(duration: 0.7)
            .repeatForever(autoreverses: true)
        ) {
            verticalOffset = -3 // Small bounce up and down
        }
    }
    
    private func stopAnimation() {
        ErrorHandler.shared.log("Stopping 8x8 cowboy animation", level: .debug)
        timer?.invalidate()
        timer = nil
    }
}

struct MicroCowboyView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 40) {
            // Small cowboy
            MicroCowboyView(pixelSize: 5)
                .background(Color.gray.opacity(0.2))
            
            // Medium cowboy
            MicroCowboyView(pixelSize: 10)
                .background(Color.gray.opacity(0.2))
            
            // Large cowboy
            MicroCowboyView(pixelSize: 15)
                .background(Color.gray.opacity(0.2))
        }
        .padding()
        .background(Color.black)
        .previewLayout(.sizeThatFits)
    }
} 