import SwiftUI

// Notification name for dismissing the animation is now in Notifications.swift

@MainActor
struct CowboyAnimationView: View {
    @State private var scale: CGFloat = 0.5
    @State private var rotation: Double = 0
    @State private var opacity: Double = 0
    @State private var showDismissButton = false
    @State private var backgroundOpacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var showingMultipleCowboys = false
    @State private var dustParticles: [DustParticle] = []
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Western-themed background using the generator
            WesternBackgroundGenerator()
                .opacity(0.7)
                .edgesIgnoringSafeArea(.all)
            
            // Darkened overlay
            Color.black.opacity(backgroundOpacity)
                .edgesIgnoringSafeArea(.all)
            
            // Dust particles for western atmosphere
            ForEach(dustParticles) { particle in
                Circle()
                    .fill(Color.brown.opacity(particle.opacity))
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
            }
            
            // Multiple smaller cowboy animations in the background (if enabled)
            if showingMultipleCowboys {
                // Top row of cowboys
                HStack(spacing: 30) {
                    // Replace with MicroCowboyView once it's included in the target
                    MicroCowboyView(pixelSize: 10, frameRate: 0.15)
                    
                    Image(systemName: "person.circle.fill") // Placeholder
                        .resizable()
                        .frame(width: 30, height: 30)
                    
                    // MicroCowboyView(pixelSize: 10, frameRate: 0.17)
                    
                    Image(systemName: "person.circle.fill") // Placeholder
                        .resizable()
                        .frame(width: 30, height: 30)
                    
                    // MicroCowboyView(pixelSize: 10, frameRate: 0.14)
                    
                    Image(systemName: "person.circle.fill") // Placeholder
                        .resizable()
                        .frame(width: 30, height: 30)
                    
                    // MicroCowboyView(pixelSize: 10, frameRate: 0.16)
                }
                .padding()
            }
            
            VStack(spacing: 0) {
                Spacer()
                
                // Main cowboy animation
                VStack {
                    // Main cowboy animation
                    ZStack {
                        // Main cowboy animation (temporarily using system icon until MicroCowboyView is fixed)
                        // MicroCowboyView(pixelSize: 20, frameRate: 0.18)
                        
                        Image(systemName: "person.circle.fill") // Placeholder
                            .resizable()
                            .frame(width: 100, height: 100)
                            .foregroundColor(.white)
                    }
                    
                    // Message text
                    Text("Wrangle your scroll, partner!")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .shadow(color: .black, radius: 2)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.brown.opacity(0.7))
                                .shadow(radius: 5)
                        )
                        .opacity(textOpacity)
                }
                
                Spacer()
                
                // Dismiss button
                if showDismissButton {
                    Button(action: {
                        dismissAnimation()
                    }) {
                        Text("OK, Partner")
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(hex: "8B4513"))
                                    .shadow(radius: 3)
                            )
                    }
                    .padding(.bottom, 40)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .padding()
        }
        .onAppear {
            startAnimation()
            generateDustParticles()
        }
        .onDisappear {
            // Clean up any resources
            dustParticles = []
        }
    }
    
    // Generate random dust particles for western atmosphere
    private func generateDustParticles() {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        
        for _ in 0..<15 {
            let randomX = CGFloat.random(in: 0...screenWidth)
            let randomY = CGFloat.random(in: 0...screenHeight)
            let size = CGFloat.random(in: 3...8)
            let opacity = Double.random(in: 0.1...0.4)
            
            dustParticles.append(DustParticle(
                id: UUID(),
                position: CGPoint(x: randomX, y: randomY),
                size: size,
                opacity: opacity
            ))
        }
        
        // Animate dust particles
        withAnimation(Animation.linear(duration: 8).repeatForever(autoreverses: false)) {
            for i in 0..<dustParticles.count {
                let newX = dustParticles[i].position.x + CGFloat.random(in: -50...50)
                let newY = dustParticles[i].position.y - CGFloat.random(in: 50...150)
                dustParticles[i].position = CGPoint(x: newX, y: newY)
            }
        }
    }
    
    private func startAnimation() {
        // Sequence of animations for a more dynamic entrance
        
        // First fade in the background
        withAnimation(.easeIn(duration: 0.5)) {
            backgroundOpacity = 0.5
        }
        
        // Then bring in the cowboy with a bounce effect
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
                rotation = 0
            }
            
            // Add a small rotation for style
            withAnimation(.easeInOut(duration: 0.3).delay(0.3)) {
                rotation = 5
            }
            
            withAnimation(.easeInOut(duration: 0.3).delay(0.6)) {
                rotation = -5
            }
            
            withAnimation(.easeInOut(duration: 0.3).delay(0.9)) {
                rotation = 0
            }
        }
        
        // Fade in the text with a slight delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeIn(duration: 0.5)) {
                textOpacity = 1.0
            }
        }
        
        // Show the multiple cowboys after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeIn(duration: 0.7)) {
                showingMultipleCowboys = true
            }
        }
        
        // Finally show the dismiss button
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                showDismissButton = true
            }
        }
    }
    
    private func dismissAnimation() {
        // Animate out in reverse order
        withAnimation(.easeOut(duration: 0.3)) {
            showDismissButton = false
            textOpacity = 0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeOut(duration: 0.3)) {
                showingMultipleCowboys = false
            }
            
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                scale = 0.1
                opacity = 0
                rotation = -10
            }
            
            withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                backgroundOpacity = 0
            }
            
            // Dismiss the view after animations complete
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                NotificationCenter.default.post(name: Notification.Name.dismissCowboyAnimation, object: nil)
            }
        }
    }
}

// Struct for dust particles
struct DustParticle: Identifiable {
    var id: UUID
    var position: CGPoint
    var size: CGFloat
    var opacity: Double
}

@MainActor
struct CowboyAnimationView_Previews: PreviewProvider {
    static var previews: some View {
        CowboyAnimationView()
    }
} 