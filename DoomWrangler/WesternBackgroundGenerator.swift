import SwiftUI

/// This file generates a pixel art western background for the app
/// It creates a desert scene with mountains, cacti, and a sunset

struct WesternBackgroundGenerator: View {
    private let width: Int
    private let height: Int
    private let extraItems: Bool
    
    // Add state for animation
    @State private var tumblePosition: CGFloat = -100
    @State private var tumbleRotation: Double = 0
    
    // Default to screen size if not specified
    init(width: Int = Int(UIScreen.main.bounds.width), 
         height: Int = Int(UIScreen.main.bounds.height),
         extraItems: Bool = false) {
        self.width = width
        self.height = height
        self.extraItems = extraItems
    }
    
    var body: some View {
        ZStack {
            // Base gradient background - sunset colors
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.05, blue: 0.2), // Dark purple
                    Color(red: 0.3, green: 0.15, blue: 0.25), // Purple
                    Color(red: 0.5, green: 0.25, blue: 0.3), // Dark orange-pink
                    Color(red: 0.7, green: 0.35, blue: 0.3)  // Light orange
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .drawingGroup() // Optimize rendering with Metal
            
            // Background "mountains" - silhouettes
            VStack {
                Spacer()
                
                // Mountains
                ZStack {
                    // Furthest mountain layer
                    Mountain(height: 120, width: width, roughness: 15, color: Color(red: 0.15, green: 0.1, blue: 0.15))
                        .offset(y: 40)
                    
                    // Middle mountain layer
                    Mountain(height: 150, width: width, roughness: 20, color: Color(red: 0.2, green: 0.12, blue: 0.17))
                        .offset(y: 70)
                    
                    // Closest mountain layer
                    Mountain(height: 180, width: width, roughness: 25, color: Color(red: 0.25, green: 0.15, blue: 0.20))
                        .offset(y: 100)
                }
                .drawingGroup() // Optimize rendering with Metal
                
                // Ground
                Rectangle()
                    .fill(Color(red: 0.35, green: 0.25, blue: 0.2))
                    .frame(width: CGFloat(width), height: 200)
            }
            
            // Add decorative elements
            if extraItems {
                VStack {
                    // Stars in the sky
                    HStack(spacing: 40) {
                        Image(systemName: "moon.stars")
                            .font(.system(size: 30))
                            .foregroundColor(.white.opacity(0.7))
                            .offset(x: CGFloat.random(in: -100...100), y: CGFloat.random(in: 50...150))
                        
                        Spacer()
                    }
                    
                    Spacer()
                    
                    // Cacti in foreground
                    HStack(spacing: 60) {
                        ForEach(0..<3) { _ in
                            Cactus(height: CGFloat.random(in: 60...120))
                                .offset(x: CGFloat.random(in: -100...100), y: CGFloat.random(in: -50...0))
                        }
                    }
                    .padding(.bottom, 40)
                }
                
                // Animated tumbleweed
                Tumbleweed()
                    .offset(x: tumblePosition, y: UIScreen.main.bounds.height * 0.75)
                    .rotationEffect(.degrees(tumbleRotation))
                    .onAppear {
                        // Animate tumbleweed rolling across the screen
                        withAnimation(Animation.linear(duration: 15).repeatForever(autoreverses: false)) {
                            tumblePosition = UIScreen.main.bounds.width + 100
                            tumbleRotation = 1080 // Multiple rotations
                        }
                    }
            }
        }
        .ignoresSafeArea()
    }
}

// Mountain shape generator
struct Mountain: View {
    let height: CGFloat
    let width: Int
    let roughness: Int
    let color: Color
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                // Start at the bottom left
                path.move(to: CGPoint(x: 0, y: height))
                
                // Generate mountain peaks
                var currentX: CGFloat = 0
                let segmentWidth: CGFloat = CGFloat(width) / CGFloat(roughness)
                
                while currentX < CGFloat(width) {
                    let randomHeight = CGFloat.random(in: height / 3...height)
                    path.addLine(to: CGPoint(x: currentX, y: height - randomHeight))
                    currentX += segmentWidth
                }
                
                // End at the bottom right
                path.addLine(to: CGPoint(x: CGFloat(width), y: height))
                path.addLine(to: CGPoint(x: CGFloat(width), y: geometry.size.height))
                path.addLine(to: CGPoint(x: 0, y: geometry.size.height))
                path.closeSubpath()
            }
            .fill(color)
        }
    }
}

// Simple cactus shape
struct Cactus: View {
    let height: CGFloat
    
    var body: some View {
        VStack(spacing: 0) {
            // Main stem
            RoundedRectangle(cornerRadius: 5)
                .fill(Color(red: 0.2, green: 0.5, blue: 0.3))
                .frame(width: 20, height: height)
            
            // Base
            RoundedRectangle(cornerRadius: 5)
                .fill(Color(red: 0.35, green: 0.25, blue: 0.2))
                .frame(width: 30, height: 10)
        }
        .overlay(
            // Arms
            HStack(spacing: 0) {
                // Left arm
                if Bool.random() {
                    VStack {
                        Spacer().frame(height: height * 0.3)
                        HStack(spacing: 0) {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color(red: 0.2, green: 0.5, blue: 0.3))
                                .frame(width: 15, height: 10)
                            Spacer()
                        }
                        Spacer()
                    }
                }
                
                Spacer().frame(width: 20) // Center space for main stem
                
                // Right arm
                if Bool.random() {
                    VStack {
                        Spacer().frame(height: height * 0.6)
                        HStack(spacing: 0) {
                            Spacer()
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color(red: 0.2, green: 0.5, blue: 0.3))
                                .frame(width: 15, height: 10)
                        }
                        Spacer()
                    }
                }
            }
        )
    }
}

// Tumbleweed shape
struct Tumbleweed: View {
    let size: CGFloat = 35
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color(red: 0.6, green: 0.4, blue: 0.2), lineWidth: 2)
                .frame(width: size, height: size)
            
            Circle()
                .stroke(Color(red: 0.6, green: 0.4, blue: 0.2), lineWidth: 2)
                .frame(width: size * 0.8, height: size * 0.8)
            
            // Add some detail lines to make it look like a tumbleweed
            ForEach(0..<8) { i in
                Rectangle()
                    .fill(Color(red: 0.6, green: 0.4, blue: 0.2))
                    .frame(width: 1, height: size * 0.7)
                    .rotationEffect(.degrees(Double(i) * 45))
            }
        }
        .shadow(color: .black.opacity(0.3), radius: 2)
    }
}

// PREVIEW
struct WesternBackgroundGenerator_Previews: PreviewProvider {
    static var previews: some View {
        WesternBackgroundGenerator(extraItems: true)
    }
}

// Add to Assets
struct WesternBackgroundImageSaver {
    static func saveToAssets() {
        // This is just a placeholder - in a real app, you would use UIGraphicsImageRenderer
        // to render the view to an image and save it to the app bundle or documents directory
        print("Background would be saved to assets")
    }
} 