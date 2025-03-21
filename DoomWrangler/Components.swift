import SwiftUI

// Implementation of WesternBackgroundGenerator
public struct WesternBackgroundGeneratorImpl: View {
    private let width: Int = 120
    private let height: Int = 80
    private let extraItems: Bool = true
    
    // Color palettes
    private let skyColors: [Color] = [
        Color(red: 0x87/255.0, green: 0xCE/255.0, blue: 0xEB/255.0),  // Sky blue
        Color(red: 0xB0/255.0, green: 0xE0/255.0, blue: 0xE6/255.0),  // Powder blue
        Color(red: 0xAD/255.0, green: 0xD8/255.0, blue: 0xE6/255.0)   // Light blue
    ]
    
    private let mountainColors: [Color] = [
        Color(red: 0x8B/255.0, green: 0x45/255.0, blue: 0x13/255.0),  // Saddle brown
        Color(red: 0xA0/255.0, green: 0x52/255.0, blue: 0x2D/255.0),  // Sienna
        Color(red: 0xCD/255.0, green: 0x85/255.0, blue: 0x3F/255.0)   // Peru
    ]
    
    private let groundColors: [Color] = [
        Color(red: 0xF4/255.0, green: 0xA4/255.0, blue: 0x60/255.0),  // Sandy brown
        Color(red: 0xDE/255.0, green: 0xB8/255.0, blue: 0x87/255.0),  // Burlywood
        Color(red: 0xD2/255.0, green: 0xB4/255.0, blue: 0x8C/255.0)   // Tan
    ]
    
    private let cactiColors: [Color] = [
        Color(red: 0x2E/255.0, green: 0x8B/255.0, blue: 0x57/255.0),  // Sea green
        Color(red: 0x3C/255.0, green: 0xB3/255.0, blue: 0x71/255.0),  // Medium sea green
        Color(red: 0x20/255.0, green: 0xB2/255.0, blue: 0xAA/255.0)   // Light sea green
    ]
    
    public init() {}
    
    public var body: some View {
        Canvas { context, size in
            // Draw sky
            for y in 0..<height/2 {
                for x in 0..<width {
                    let pixelSize = size.width / CGFloat(width)
                    let color = skyColors[y % skyColors.count]
                    drawPixel(context: context, x: x, y: y, pixelSize: pixelSize, color: color)
                }
            }
            
            // Draw mountains
            drawMountains(context: context, size: size)
            
            // Draw ground
            for y in height/2..<height {
                for x in 0..<width {
                    let pixelSize = size.width / CGFloat(width)
                    let color = groundColors[(y - height/2) % groundColors.count]
                    drawPixel(context: context, x: x, y: y, pixelSize: pixelSize, color: color)
                }
            }
            
            // Draw desert items (cacti, rocks)
            if extraItems {
                drawDesertItems(context: context, size: size)
            }
        }
        .aspectRatio(CGFloat(width) / CGFloat(height), contentMode: .fill)
        .edgesIgnoringSafeArea(.all)
    }
    
    private func drawPixel(context: GraphicsContext, x: Int, y: Int, pixelSize: CGFloat, color: Color) {
        let rect = CGRect(
            x: CGFloat(x) * pixelSize,
            y: CGFloat(y) * pixelSize,
            width: pixelSize,
            height: pixelSize
        )
        context.fill(Path(rect), with: .color(color))
    }
    
    private func drawMountains(context: GraphicsContext, size: CGSize) {
        let pixelSize = size.width / CGFloat(width)
        let mountainHeight = height / 4
        
        // Draw 3 mountains of different sizes
        drawMountain(context: context, centerX: width / 4, baseY: height / 2, height: mountainHeight, width: width / 3, pixelSize: pixelSize, color: mountainColors[0])
        drawMountain(context: context, centerX: width / 2, baseY: height / 2, height: mountainHeight + 2, width: width / 2, pixelSize: pixelSize, color: mountainColors[1])
        drawMountain(context: context, centerX: 3 * width / 4, baseY: height / 2, height: mountainHeight - 2, width: width / 4, pixelSize: pixelSize, color: mountainColors[2])
    }
    
    private func drawMountain(context: GraphicsContext, centerX: Int, baseY: Int, height: Int, width: Int, pixelSize: CGFloat, color: Color) {
        for y in 0..<height {
            let rowWidth = width * (height - y) / height
            let startX = centerX - rowWidth / 2
            let endX = centerX + rowWidth / 2
            
            for x in startX..<endX {
                if x >= 0 && x < self.width {
                    drawPixel(context: context, x: x, y: baseY - y, pixelSize: pixelSize, color: color)
                }
            }
        }
    }
    
    private func drawDesertItems(context: GraphicsContext, size: CGSize) {
        let pixelSize = size.width / CGFloat(width)
        
        // Draw cacti
        drawCactus(context: context, x: width / 6, y: height / 2 + 5, pixelSize: pixelSize)
        drawCactus(context: context, x: 2 * width / 3, y: height / 2 + 3, pixelSize: pixelSize)
        
        // Draw rocks
        drawRock(context: context, x: width / 3, y: height / 2 + 8, pixelSize: pixelSize)
        drawRock(context: context, x: 5 * width / 6, y: height / 2 + 10, pixelSize: pixelSize)
    }
    
    private func drawCactus(context: GraphicsContext, x: Int, y: Int, pixelSize: CGFloat) {
        let cactusHeight = 10
        let cactusWidth = 4
        
        // Draw main stem
        for cy in 0..<cactusHeight {
            for cx in 0..<cactusWidth {
                drawPixel(context: context, x: x + cx, y: y - cy, pixelSize: pixelSize, color: cactiColors[0])
            }
        }
        
        // Draw arm
        for cy in cactusHeight/2..<cactusHeight/2 + 5 {
            for cx in cactusWidth..<cactusWidth + 3 {
                drawPixel(context: context, x: x + cx, y: y - cy, pixelSize: pixelSize, color: cactiColors[1])
            }
        }
    }
    
    private func drawRock(context: GraphicsContext, x: Int, y: Int, pixelSize: CGFloat) {
        let rockWidth = 5
        let rockHeight = 3
        
        for ry in 0..<rockHeight {
            for rx in 0..<rockWidth {
                let color = Color.gray.opacity(0.7 + Double(rx + ry) / Double(rockWidth + rockHeight) * 0.3)
                drawPixel(context: context, x: x + rx, y: y - ry, pixelSize: pixelSize, color: color)
            }
        }
    }
}

// Implementation of LassoMiniGame
public struct LassoMiniGameImpl: View {
    @Environment(\.dismiss) private var dismiss
    
    // Game state
    @State private var score = 0
    @State private var timeRemaining = 60
    @State private var gameActive = false
    @State private var gameOver = false
    
    // Lasso properties
    @State private var lassoPosition = CGPoint(x: 200, y: 400)
    @State private var lassoThrown = false
    @State private var lassoAnimation = false
    
    // Targets
    @State private var targets: [Target] = []
    
    // Timers
    @State private var gameTimer: Timer?
    @State private var targetTimer: Timer?
    
    struct Target: Identifiable {
        let id = UUID()
        var position: CGPoint
        let type: TargetType
        var caught = false
        var speed: Double
    }
    
    enum TargetType {
        case tumbleweed, cactus
        
        var pixelGrid: CowboyPixelArtImpl.PixelGrid {
            switch self {
            case .tumbleweed:
                return CowboyPixelArtImpl.PixelGrid.tumbleweed
            case .cactus:
                return CowboyPixelArtImpl.PixelGrid.cactus
            }
        }
        
        var points: Int {
            switch self {
            case .tumbleweed: return 10
            case .cactus: return -20
            }
        }
        
        var size: CGFloat {
            switch self {
            case .tumbleweed: return 40
            case .cactus: return 50
            }
        }
    }
    
    public init() {}
    
    public var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                WesternBackgroundGeneratorImpl()
                    .edgesIgnoringSafeArea(.all)
                
                VStack {
                    // Score and time display
                    HStack {
                        Text("Score: \(score)")
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.brown.opacity(0.7))
                            .cornerRadius(10)
                        
                        Spacer()
                        
                        Text("Time: \(timeRemaining)")
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.brown.opacity(0.7))
                            .cornerRadius(10)
                    }
                    .padding()
                    
                    Spacer()
                }
                
                // Game elements
                if gameActive {
                    // Targets
                    ForEach(targets) { target in
                        if !target.caught {
                            PixelArtViewImpl(
                                pixelGrid: target.type.pixelGrid,
                                pixelSize: 3,
                                primaryColor: target.type == .tumbleweed ? .brown : .green
                            )
                            .position(target.position)
                        }
                    }
                    
                    // Lasso
                    Circle()
                        .stroke(Color.yellow, lineWidth: 3)
                        .frame(width: lassoThrown ? 60 : 30, height: lassoThrown ? 60 : 30)
                        .position(lassoPosition)
                        .scaleEffect(lassoAnimation ? 1.2 : 1.0)
                        .animation(.easeInOut(duration: 0.2), value: lassoAnimation)
                }
                
                // Game over screen
                if gameOver {
                    VStack {
                        Text("Game Over!")
                            .font(.system(size: 36, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                        
                        Text("Final Score: \(score)")
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding()
                        
                        Button(action: {
                            resetGame()
                            startGame()
                        }) {
                            Text("Play Again")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.brown)
                                .cornerRadius(10)
                        }
                        .padding()
                        
                        Button(action: {
                            dismiss()
                        }) {
                            Text("Exit")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(10)
                        }
                    }
                    .padding(30)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(20)
                }
                
                // Start screen
                if !gameActive && !gameOver {
                    VStack {
                        Text("Lasso Mini-Game")
                            .font(.system(size: 32, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                        
                        Text("Catch tumbleweeds for points.\nAvoid cacti!")
                            .font(.system(size: 18, weight: .medium, design: .monospaced))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                        
                        Button(action: {
                            startGame()
                        }) {
                            Text("Start Game")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.brown)
                                .cornerRadius(10)
                        }
                        .padding()
                    }
                    .padding(30)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(20)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if gameActive {
                            lassoPosition = value.location
                        }
                    }
                    .onEnded { value in
                        if gameActive {
                            throwLasso(at: value.location)
                        }
                    }
            )
            .onAppear {
                resetGame()
            }
            .onDisappear {
                endGame()
            }
        }
    }
    
    private func startGame() {
        gameActive = true
        gameOver = false
        
        // Create initial targets
        createTargets()
        
        // Start game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                endGame()
                gameOver = true
            }
        }
        
        // Start target movement timer
        targetTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            moveTargets()
        }
    }
    
    private func resetGame() {
        score = 0
        timeRemaining = 60
        targets = []
        gameActive = false
        gameOver = false
        
        // Cancel any existing timers
        gameTimer?.invalidate()
        targetTimer?.invalidate()
    }
    
    private func endGame() {
        gameActive = false
        
        // Cancel timers
        gameTimer?.invalidate()
        targetTimer?.invalidate()
    }
    
    private func createTargets() {
        // Clear existing targets
        targets = []
        
        // Create initial targets
        for _ in 0..<5 {
            let randomY = CGFloat.random(in: 100...500)
            let target = Target(
                position: CGPoint(x: -50, y: randomY),
                type: Bool.random() ? .tumbleweed : .cactus,
                speed: Double.random(in: 2...5)
            )
            targets.append(target)
        }
    }
    
    private func moveTargets() {
        // Move existing targets
        for i in 0..<targets.count {
            if !targets[i].caught {
                targets[i].position.x += targets[i].speed
                
                // Remove targets that have moved off screen
                if targets[i].position.x > UIScreen.main.bounds.width + 50 {
                    targets[i].position.x = -50
                    targets[i].position.y = CGFloat.random(in: 100...500)
                }
            }
        }
        
        // Randomly add new targets
        if targets.count < 10 && Int.random(in: 0...100) < 2 {
            let randomY = CGFloat.random(in: 100...500)
            let target = Target(
                position: CGPoint(x: -50, y: randomY),
                type: Bool.random() ? .tumbleweed : .cactus,
                speed: Double.random(in: 2...5)
            )
            targets.append(target)
        }
    }
    
    private func throwLasso(at position: CGPoint) {
        lassoThrown = true
        lassoAnimation = true
        
        // Check for caught targets
        for i in 0..<targets.count {
            if !targets[i].caught {
                let distance = hypot(targets[i].position.x - position.x, targets[i].position.y - position.y)
                
                if distance < 40 {
                    targets[i].caught = true
                    score += targets[i].type.points
                    
                    // Create a new target to replace the caught one
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        let randomY = CGFloat.random(in: 100...500)
                        let target = Target(
                            position: CGPoint(x: -50, y: randomY),
                            type: Bool.random() ? .tumbleweed : .cactus,
                            speed: Double.random(in: 2...5)
                        )
                        targets.append(target)
                    }
                }
            }
        }
        
        // Reset lasso after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            lassoAnimation = false
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                lassoThrown = false
            }
        }
    }
}

// Implementation of CowboyPixelArt
public struct CowboyPixelArtImpl {
    public struct PixelGrid {
        public let pixels: [[Int]]
        public let palette: [Color]
        
        public init(pixels: [[Int]], palette: [Color]) {
            self.pixels = pixels
            self.palette = palette
        }
        
        // Cowboy animation frames
        public static let frame1: PixelGrid = PixelGrid(
            pixels: [
                [0,0,0,0,1,1,1,1,0,0,0,0],
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,0,0,1,1,1,1,0,0,0,0],
                [0,0,0,2,2,2,2,2,2,0,0,0],
                [0,0,2,2,2,2,2,2,2,2,0,0],
                [0,0,2,2,2,2,2,2,2,2,0,0],
                [0,0,2,2,2,2,2,2,2,2,0,0],
                [0,0,0,2,2,0,0,2,2,0,0,0],
                [0,0,0,2,0,0,0,0,2,0,0,0],
                [0,0,0,2,0,0,0,0,2,0,0,0]
            ],
            palette: [.clear, .black, .brown]
        )
        
        public static let frame2: PixelGrid = PixelGrid(
            pixels: [
                [0,0,0,0,1,1,1,1,0,0,0,0],
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,0,0,1,1,1,1,0,0,0,0],
                [0,0,0,2,2,2,2,2,2,0,0,0],
                [0,0,2,2,2,2,2,2,2,2,0,0],
                [0,0,2,2,2,2,2,2,2,2,0,0],
                [0,0,2,2,2,2,2,2,2,2,0,0],
                [0,0,0,0,2,2,2,2,0,0,0,0],
                [0,0,0,0,2,0,0,2,0,0,0,0],
                [0,0,0,2,0,0,0,0,2,0,0,0]
            ],
            palette: [.clear, .black, .brown]
        )
        
        // Standing cowboy
        public static let standingCowboy: PixelGrid = PixelGrid(
            pixels: [
                [0,0,0,0,1,1,1,1,0,0,0,0],
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,0,0,1,1,1,1,0,0,0,0],
                [0,0,0,2,2,2,2,2,2,0,0,0],
                [0,0,2,2,2,2,2,2,2,2,0,0],
                [0,0,2,2,2,2,2,2,2,2,0,0],
                [0,0,2,2,2,2,2,2,2,2,0,0],
                [0,0,0,2,2,0,0,2,2,0,0,0],
                [0,0,0,2,0,0,0,0,2,0,0,0],
                [0,0,0,2,0,0,0,0,2,0,0,0]
            ],
            palette: [.clear, .black, .brown]
        )
        
        // Cowboy hat
        public static let cowboyHat: PixelGrid = PixelGrid(
            pixels: [
                [0,0,0,1,1,1,1,1,1,0,0,0],
                [0,0,1,2,2,2,2,2,2,1,0,0],
                [0,1,2,2,2,2,2,2,2,2,1,0],
                [1,1,1,1,1,1,1,1,1,1,1,1]
            ],
            palette: [.clear, .black, .brown]
        )
        
        // Tumbleweed
        public static let tumbleweed: PixelGrid = PixelGrid(
            pixels: [
                [0,0,1,1,1,1,0,0],
                [0,1,1,1,1,1,1,0],
                [1,1,1,1,1,1,1,1],
                [1,1,1,1,1,1,1,1],
                [1,1,1,1,1,1,1,1],
                [1,1,1,1,1,1,1,1],
                [0,1,1,1,1,1,1,0],
                [0,0,1,1,1,1,0,0]
            ],
            palette: [.clear, Color(red: 0xD2/255.0, green: 0xB4/255.0, blue: 0x8C/255.0)] // Tan color for tumbleweed
        )
        
        // Cactus
        public static let cactus: PixelGrid = PixelGrid(
            pixels: [
                [0,0,0,1,1,0,0,0],
                [0,0,1,1,1,1,0,0],
                [0,0,1,1,1,1,0,0],
                [0,0,1,1,1,1,0,0],
                [1,1,1,1,1,1,0,0],
                [1,1,1,1,1,1,0,0],
                [0,0,1,1,1,1,0,0],
                [0,0,1,1,1,1,0,0],
                [0,0,1,1,1,1,0,0],
                [0,0,1,1,1,1,0,0]
            ],
            palette: [.clear, Color(red: 0x2E/255.0, green: 0x8B/255.0, blue: 0x57/255.0)] // Green color for cactus
        )
    }
    
    public static let defaultFrame: PixelGrid = PixelGrid.frame1
    public static let animationFrames: [PixelGrid] = [PixelGrid.frame1, PixelGrid.frame2]
}

// View that renders a CowboyPixelArtImpl.PixelGrid
public struct PixelArtViewImpl: View {
    let grid: CowboyPixelArtImpl.PixelGrid
    let pixelSize: CGFloat
    let primaryColor: Color
    
    public init(pixelGrid: CowboyPixelArtImpl.PixelGrid, pixelSize: CGFloat = 5, primaryColor: Color = .black) {
        self.grid = pixelGrid
        self.pixelSize = pixelSize
        self.primaryColor = primaryColor
    }
    
    public var body: some View {
        Canvas { context, size in
            // Group pixels by color for more efficient rendering
            var colorPaths: [Int: Path] = [:]
            
            // Create paths for each color
            for (y, row) in grid.pixels.enumerated() {
                for (x, colorIndex) in row.enumerated() {
                    if colorIndex > 0 { // Skip transparent pixels (0)
                        let rect = CGRect(
                            x: CGFloat(x) * pixelSize,
                            y: CGFloat(y) * pixelSize,
                            width: pixelSize,
                            height: pixelSize
                        )
                        
                        if colorPaths[colorIndex] == nil {
                            colorPaths[colorIndex] = Path()
                        }
                        
                        colorPaths[colorIndex]?.addRect(rect)
                    }
                }
            }
            
            // Draw each color's path
            for (colorIndex, path) in colorPaths {
                if colorIndex < grid.palette.count {
                    context.fill(path, with: .color(grid.palette[colorIndex]))
                }
            }
        }
        .frame(
            width: CGFloat(grid.pixels.first?.count ?? 0) * pixelSize,
            height: CGFloat(grid.pixels.count) * pixelSize
        )
        .drawingGroup() // Optimize rendering with Metal
    }
} 