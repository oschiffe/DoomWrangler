import SwiftUI

@MainActor
struct LassoMiniGame: View {
    @Environment(\.dismiss) private var dismiss
    
    // Game state
    @State private var score = 0
    @State private var timeRemaining = 30
    @State private var gameActive = false
    @State private var gameOver = false
    
    // Optional RanchSystem to update with points
    var ranchSystem: RanchSystem?
    
    // Lasso properties
    @State private var lassoPosition = CGPoint(x: 0, y: 0)
    @State private var lassoThrown = false
    @State private var lassoAnimation = 0.0
    
    // Targets
    @State private var targets: [Target] = []
    
    // Game timer
    @State private var gameTimer: Timer?
    @State private var targetTimer: Timer?
    
    // Default initializer
    init() {
        self.ranchSystem = nil
    }
    
    // Initializer that accepts a RanchSystem
    init(ranchSystem: RanchSystem) {
        self.ranchSystem = ranchSystem
    }
    
    struct Target: Identifiable {
        let id = UUID()
        var position: CGPoint
        let type: TargetType
        var caught = false
        var speed: Double
    }
    
    enum TargetType {
        case tumbleweed
        case cactus
        
        var pixelGrid: PixelGrid {
            switch self {
            case .tumbleweed:
                return PixelGrid.tumbleweed
            case .cactus:
                return PixelGrid.cactus
            }
        }
        
        var points: Int {
            switch self {
            case .tumbleweed: return 10
            case .cactus: return 5
            }
        }
        
        var size: CGFloat {
            switch self {
            case .tumbleweed: return 40
            case .cactus: return 50
            }
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                WesternBackgroundGenerator()
                    .opacity(0.8)
                    .edgesIgnoringSafeArea(.all)
                
                // Score and Time
                VStack {
                    HStack {
                        Text("Score: \(score)")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 2)
                            .padding()
                        
                        Spacer()
                        
                        Text("Time: \(timeRemaining)")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 2)
                            .padding()
                    }
                    
                    Spacer()
                }
                
                // Game elements
                if gameActive {
                    // Targets
                    ForEach(targets) { target in
                        if !target.caught {
                            PixelArtView(
                                pixelGrid: target.type.pixelGrid,
                                pixelSize: 5,
                                primaryColor: target.type == .tumbleweed ? .brown : .green
                            )
                            .frame(width: target.type.size, height: target.type.size)
                            .position(target.position)
                        }
                    }
                    
                    // Lasso
                    if lassoThrown {
                        // Lasso rope
                        Path { path in
                            path.move(to: CGPoint(x: geometry.size.width * 0.5, y: geometry.size.height * 0.85))
                            path.addQuadCurve(
                                to: lassoPosition,
                                control: CGPoint(
                                    x: geometry.size.width * 0.5 + (lassoPosition.x - geometry.size.width * 0.5) * 0.5,
                                    y: geometry.size.height * 0.6
                                )
                            )
                        }
                        .stroke(Color.brown, lineWidth: 3)
                        
                        // Lasso loop
                        Circle()
                            .strokeBorder(Color.brown, lineWidth: 3)
                            .frame(width: 40 + lassoAnimation, height: 40 + lassoAnimation)
                            .position(lassoPosition)
                    }
                    
                    // Player (cowboy)
                    PixelArtView(
                        pixelGrid: PixelGrid.standingCowboy,
                        pixelSize: 4,
                        primaryColor: .brown
                    )
                    .frame(width: 80, height: 120)
                    .position(x: geometry.size.width * 0.5, y: geometry.size.height * 0.85)
                } else if gameOver {
                    // Game over screen
                    VStack {
                        Text("Game Over!")
                            .font(.system(size: 40, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding()
                        
                        Text("Final Score: \(score)")
                            .font(.system(size: 30, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding()
                        
                        Button(action: resetGame) {
                            Text("Play Again")
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.brown)
                                .cornerRadius(10)
                        }
                        .padding()
                        
                        Button(action: { dismiss() }) {
                            Text("Exit")
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(10)
                        }
                    }
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(20)
                    .padding()
                } else {
                    // Start screen
                    VStack {
                        Text("Lasso Mini Game")
                            .font(.system(size: 36, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding()
                        
                        Text("Tap to throw your lasso and catch tumbleweeds!")
                            .font(.system(size: 18, design: .monospaced))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                        
                        Button(action: startGame) {
                            Text("Start Game")
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.brown)
                                .cornerRadius(10)
                        }
                        .padding()
                    }
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(20)
                    .padding()
                }
            }
            .onTapGesture { location in
                if gameActive && !lassoThrown {
                    throwLasso(at: location)
                }
            }
            .onDisappear {
                stopGameTimers()
            }
        }
    }
    
    // Game functions
    private func startGame() {
        score = 0
        timeRemaining = 30
        gameActive = true
        gameOver = false
        targets = []
        
        // Create initial targets
        createTargets()
        
        // Start game timers
        startGameTimers()
    }
    
    private func resetGame() {
        stopGameTimers()
        startGame()
    }
    
    private func endGame() {
        gameActive = false
        gameOver = true
        gameTimer?.invalidate()
        targetTimer?.invalidate()
        
        // Award ranch planks based on score
        awardRanchPlanks()
    }
    
    private func awardRanchPlanks() {
        guard let ranchSystem = self.ranchSystem else { return }
        
        // Convert score to ranch planks (1 ranch plank per 10 points)
        let planksEarned = max(score / 10, 1) // Minimum 1 plank
        
        // Add to ranch system
        ranchSystem.earnRanchPlanks(planksEarned)
        
        // Schedule notification
        NotificationHandler.shared.scheduleRanchRewardNotification(reward: planksEarned)
        
        ErrorHandler.shared.log("Awarded \(planksEarned) ranch planks from Lasso Mini Game", level: .info)
    }
    
    private func startGameTimers() {
        // Main game timer - counts down time remaining
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            Task { @MainActor in
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.endGame()
                }
            }
        }
        
        // Target movement timer
        targetTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            Task { @MainActor in
                self.moveTargets()
                
                // Create new targets occasionally
                if Int.random(in: 0...100) < 5 {
                    self.createNewTarget()
                }
            }
        }
    }
    
    private func stopGameTimers() {
        gameTimer?.invalidate()
        gameTimer = nil
        
        targetTimer?.invalidate()
        targetTimer = nil
    }
    
    private func createTargets() {
        // Create initial targets
        for _ in 0...3 {
            createNewTarget()
        }
    }
    
    private func createNewTarget() {
        guard targets.count < 10 else { return }
        
        let targetType: TargetType = Bool.random() ? .tumbleweed : .cactus
        let screenWidth = UIScreen.main.bounds.width
        
        // Create target on either left or right side
        let startFromLeft = Bool.random()
        let xPosition = startFromLeft ? -50 : screenWidth + 50
        let yPosition = CGFloat.random(in: UIScreen.main.bounds.height * 0.3...UIScreen.main.bounds.height * 0.7)
        
        let target = Target(
            position: CGPoint(x: xPosition, y: yPosition),
            type: targetType,
            speed: Double.random(in: 3...8) * (startFromLeft ? 1 : -1) // Positive for left to right, negative for right to left
        )
        
        targets.append(target)
    }
    
    private func moveTargets() {
        let screenWidth = UIScreen.main.bounds.width
        
        // Update positions and remove offscreen targets
        targets = targets.compactMap { target in
            var updatedTarget = target
            
            if !target.caught {
                let newX = target.position.x + target.speed
                
                // Check if target is still on screen
                if newX < -100 || newX > screenWidth + 100 {
                    return nil // Remove from array
                }
                
                updatedTarget.position = CGPoint(x: newX, y: target.position.y)
            } else {
                // Animate caught targets upward and eventually remove them
                updatedTarget.position = CGPoint(x: target.position.x, y: target.position.y - 2)
                
                if target.position.y < -50 {
                    return nil // Remove from array
                }
            }
            
            return updatedTarget
        }
    }
    
    private func throwLasso(at location: CGPoint) {
        lassoThrown = true
        lassoPosition = location
        
        // Animate lasso
        withAnimation(.easeInOut(duration: 0.3).repeatCount(3, autoreverses: true)) {
            lassoAnimation = 30
        }
        
        // Check for caught targets
        checkCaughtTargets()
        
        // Reset lasso after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            lassoThrown = false
            lassoAnimation = 0
        }
    }
    
    private func checkCaughtTargets() {
        for i in 0..<targets.count {
            guard !targets[i].caught else { continue }
            
            let distance = hypot(
                lassoPosition.x - targets[i].position.x,
                lassoPosition.y - targets[i].position.y
            )
            
            // Check if target is within lasso range
            if distance < 50 {
                targets[i].caught = true
                score += targets[i].type.points
            }
        }
    }
}

// MARK: - Preview
@MainActor
struct LassoMiniGame_Previews: PreviewProvider {
    static var previews: some View {
        LassoMiniGame()
    }
} 