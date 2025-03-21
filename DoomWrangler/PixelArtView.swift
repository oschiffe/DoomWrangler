import SwiftUI
import Foundation

// Use PixelGrid from CowboyPixelArt.swift instead of redefining it here

// Extension to add convenience properties to PixelGrid
extension PixelGrid {
    var width: Int {
        return pixels.isEmpty ? 0 : pixels[0].count
    }
    
    var height: Int {
        return pixels.count
    }
    
    func getPixel(x: Int, y: Int) -> Int {
        guard y < pixels.count && x < pixels[y].count else {
            return 0
        }
        return pixels[y][x]
    }
}

/// A view that renders pixel art based on a pixel grid
@MainActor
struct PixelArtView: View {
    let pixelGrid: PixelGrid
    let pixelSize: CGFloat
    let primaryColor: Color
    let secondaryColor: Color
    
    init(pixelGrid: PixelGrid, pixelSize: CGFloat = 5, primaryColor: Color = .black, secondaryColor: Color = .white) {
        self.pixelGrid = pixelGrid
        self.pixelSize = pixelSize
        self.primaryColor = primaryColor
        self.secondaryColor = secondaryColor
    }
    
    var body: some View {
        Canvas { context, size in
            let pixelWidth = size.width / CGFloat(pixelGrid.width)
            let pixelHeight = size.height / CGFloat(pixelGrid.height)
            
            for y in 0..<pixelGrid.height {
                for x in 0..<pixelGrid.width {
                    let pixelValue = pixelGrid.getPixel(x: x, y: y)
                    
                    // Skip transparent pixels (value 0)
                    if pixelValue == 0 {
                        continue
                    }
                    
                    // Determine color based on pixel value
                    let color: Color
                    if pixelValue == 1 {
                        color = primaryColor
                    } else if pixelValue == 2 {
                        color = secondaryColor
                    } else {
                        // For other values, use a color from the standard color map
                        color = ColorMap.standardColors[pixelValue % ColorMap.standardColors.count]
                    }
                    
                    // Draw the pixel
                    let rect = CGRect(
                        x: CGFloat(x) * pixelWidth,
                        y: CGFloat(y) * pixelHeight,
                        width: pixelWidth,
                        height: pixelHeight
                    )
                    
                    let path = Path(rect)
                    context.fill(path, with: .color(color))
                }
            }
        }
    }
}

/// A view that renders pixel art with custom colors for each pixel
@MainActor
struct ColorPixelArtView: View {
    let pixelGrid: PixelGrid
    let pixelSize: CGFloat
    let colorMap: [Int: Color]
    
    init(pixelGrid: PixelGrid, pixelSize: CGFloat = 5, colorMap: [Int: Color]? = nil) {
        self.pixelGrid = pixelGrid
        self.pixelSize = pixelSize
        
        if let customColorMap = colorMap {
            self.colorMap = customColorMap
        } else {
            // Create a default color map
            var defaultMap: [Int: Color] = [:]
            for i in 0..<ColorMap.standardColors.count {
                defaultMap[i] = ColorMap.standardColors[i]
            }
            self.colorMap = defaultMap
        }
    }
    
    var body: some View {
        Canvas { context, size in
            let pixelWidth = size.width / CGFloat(pixelGrid.width)
            let pixelHeight = size.height / CGFloat(pixelGrid.height)
            
            for y in 0..<pixelGrid.height {
                for x in 0..<pixelGrid.width {
                    let pixelValue = pixelGrid.getPixel(x: x, y: y)
                    
                    // Skip transparent pixels (value 0)
                    if pixelValue == 0 {
                        continue
                    }
                    
                    // Get color from the color map or use a default
                    let color = colorMap[pixelValue] ?? Color.gray
                    
                    // Draw the pixel
                    let rect = CGRect(
                        x: CGFloat(x) * pixelWidth,
                        y: CGFloat(y) * pixelHeight,
                        width: pixelWidth,
                        height: pixelHeight
                    )
                    
                    let path = Path(rect)
                    context.fill(path, with: .color(color))
                }
            }
        }
    }
}

/// Standard color map for pixel art
struct ColorMap {
    static let standardColors: [Color] = [
        .clear,             // 0: Transparent
        .black,             // 1: Black
        .white,             // 2: White
        .red,               // 3: Red
        .blue,              // 4: Blue
        .green,             // 5: Green
        .yellow,            // 6: Yellow
        .orange,            // 7: Orange
        .purple,            // 8: Purple
        .gray,              // 9: Gray
        .pink,              // 10: Pink
        .brown              // 11: Brown
    ]
}

// Preview
struct PixelArtView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            // Example 1: Cowboy hat
            PixelArtView(
                pixelGrid: PixelGrid(
                    pixels: [
                        [0, 0, 0, 1, 1, 1, 1, 0, 0, 0],
                        [0, 0, 1, 1, 1, 1, 1, 1, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 1, 1, 1, 1, 0, 0, 0],
                        [0, 0, 0, 1, 1, 1, 1, 0, 0, 0],
                        [0, 0, 0, 1, 1, 1, 1, 0, 0, 0],
                        [0, 0, 0, 1, 1, 1, 1, 0, 0, 0],
                        [0, 0, 0, 1, 1, 1, 1, 0, 0, 0],
                        [0, 0, 0, 1, 1, 1, 1, 0, 0, 0],
                        [0, 0, 0, 1, 1, 1, 1, 0, 0, 0],
                        [0, 0, 1, 1, 1, 1, 1, 1, 0, 0]
                    ],
                    colorPalette: [.clear, Color(hex: "8B4513")]
                ),
                pixelSize: 10,
                primaryColor: Color(hex: "8B4513"),
                secondaryColor: Color(hex: "D2B48C")
            )
            .frame(width: 100, height: 100)
            
            // Example 2: Frame
            PixelArtView(
                pixelGrid: PixelGrid(
                    pixels: [
                        [1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
                        [1, 0, 0, 0, 0, 0, 0, 0, 0, 1],
                        [1, 0, 0, 0, 0, 0, 0, 0, 0, 1],
                        [1, 0, 0, 0, 0, 0, 0, 0, 0, 1],
                        [1, 0, 0, 0, 0, 0, 0, 0, 0, 1],
                        [1, 0, 0, 0, 0, 0, 0, 0, 0, 1],
                        [1, 0, 0, 0, 0, 0, 0, 0, 0, 1],
                        [1, 0, 0, 0, 0, 0, 0, 0, 0, 1],
                        [1, 0, 0, 0, 0, 0, 0, 0, 0, 1],
                        [1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
                    ],
                    colorPalette: [.clear, .black]
                ),
                pixelSize: 10,
                primaryColor: .black,
                secondaryColor: .white
            )
            .frame(width: 100, height: 100)
            
            // Additional examples from the second preview
            PixelArtView(
                pixelGrid: PixelGrid.cowboyHat,
                pixelSize: 10,
                primaryColor: .brown
            )
            .border(Color.gray)
            
            PixelArtView(
                pixelGrid: PixelGrid.frame1,
                pixelSize: 15,
                primaryColor: .brown
            )
            .border(Color.gray)
        }
        .padding()
        .background(Color.gray.opacity(0.2))
    }
}

// View to render pixel art from a boolean matrix
@MainActor
struct PixelArtView_Bool: View {
    let grid: [[Bool]]
    let pixelSize: CGFloat
    let onColor: Color
    let offColor: Color
    
    init(grid: [[Bool]], pixelSize: CGFloat = 5, onColor: Color = .black, offColor: Color = .clear) {
        ErrorHandler.shared.log("Initializing PixelArtView with grid size: \(grid.count)x\(grid.first?.count ?? 0)", level: .debug)
        self.grid = grid
        self.pixelSize = pixelSize
        self.onColor = onColor
        self.offColor = offColor
    }
    
    // Initializer that works with PixelGrid
    init(pixelGrid: PixelGrid, pixelSize: CGFloat = 5, primaryColor: Color = .black) {
        let gridSize = "\(pixelGrid.pixels.count)x\(pixelGrid.pixels.first?.count ?? 0)"
        ErrorHandler.shared.log("Initializing PixelArtView from PixelGrid: \(gridSize)", level: .debug)
        
        // Safely convert PixelGrid to boolean grid
        self.grid = pixelGrid.pixels.map { row in
            row.map { $0 > 0 }
        }
        self.pixelSize = pixelSize
        self.onColor = primaryColor
        self.offColor = .clear
    }
    
    // Convenience initializer that works with the PixelGrid type
    init(foregroundColor: Color = .black, backgroundColor: Color = .clear, pixelSize: CGFloat = 5) {
        ErrorHandler.shared.log("Initializing PixelArtView with default cowboy frame", level: .debug)
        // Use the cowboy frame by default
        let pixelGrid = CowboyPixelArt.defaultFrame
        self.grid = pixelGrid.pixels.map { row in 
            row.map { $0 > 0 }
        }
        self.pixelSize = pixelSize
        self.onColor = foregroundColor
        self.offColor = backgroundColor
    }
    
    var body: some View {
        Canvas { context, size in
            // More efficient rendering by pre-calculating paths for both on and off colors
            let onPixels = Path { path in
                for (y, row) in grid.enumerated() {
                    for (x, isOn) in row.enumerated() {
                        if isOn {
                            let rect = CGRect(
                                x: CGFloat(x) * pixelSize,
                                y: CGFloat(y) * pixelSize,
                                width: pixelSize,
                                height: pixelSize
                            )
                            path.addRect(rect)
                        }
                    }
                }
            }
            
            // Fill the path with the foreground color
            context.fill(onPixels, with: .color(onColor))
            
            // If the background color isn't clear, draw background pixels too
            if offColor != .clear {
                let offPixels = Path { path in
                    for (y, row) in grid.enumerated() {
                        for (x, isOn) in row.enumerated() {
                            if !isOn {
                                let rect = CGRect(
                                    x: CGFloat(x) * pixelSize,
                                    y: CGFloat(y) * pixelSize,
                                    width: pixelSize,
                                    height: pixelSize
                                )
                                path.addRect(rect)
                            }
                        }
                    }
                }
                context.fill(offPixels, with: .color(offColor))
            }
        }
        .onAppear {
            ErrorHandler.shared.log("PixelArtView appeared", level: .debug)
        }
        .onDisappear {
            ErrorHandler.shared.log("PixelArtView disappeared", level: .debug)
        }
    }
}

// Extension to create a bitmap from a PixelArtView
@MainActor
extension PixelArtView_Bool {
    func asBitmap(width: Int, height: Int) -> UIImage? {
        ErrorHandler.shared.log("Creating bitmap from PixelArtView", level: .debug)
        
        guard !grid.isEmpty && grid.first?.isEmpty == false else {
            ErrorHandler.shared.recordError("Cannot create bitmap from empty grid", context: "PixelArtView.asBitmap")
            return nil
        }
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format)
        
        return renderer.image { context in
            for (y, row) in grid.enumerated() {
                for (x, isOn) in row.enumerated() {
                    let fillColor: UIColor
                    if isOn {
                        fillColor = UIColor(onColor)
                    } else {
                        fillColor = UIColor(offColor)
                    }
                    
                    fillColor.setFill()
                    
                    let pixelWidth = CGFloat(width) / CGFloat(row.count)
                    let pixelHeight = CGFloat(height) / CGFloat(grid.count)
                    
                    let rect = CGRect(
                        x: CGFloat(x) * pixelWidth,
                        y: CGFloat(y) * pixelHeight,
                        width: pixelWidth,
                        height: pixelHeight
                    )
                    
                    context.cgContext.fill(rect)
                }
            }
        }
    }
}

// Animated pixel art view
@MainActor
struct AnimatedPixelArtView: View {
    let frames: [PixelGrid]
    let pixelSize: CGFloat
    let primaryColor: Color
    let frameRate: Double
    
    @State private var currentFrameIndex = 0
    @State private var timer: Timer?
    
    init(frames: [PixelGrid], pixelSize: CGFloat = 5, primaryColor: Color = .black, frameRate: Double = 0.1) {
        ErrorHandler.shared.log("Initializing AnimatedPixelArtView with \(frames.count) frames", level: .debug)
        self.frames = frames
        self.pixelSize = pixelSize
        self.primaryColor = primaryColor
        self.frameRate = frameRate
    }
    
    var body: some View {
        PixelArtView(
            pixelGrid: frames[currentFrameIndex],
            pixelSize: pixelSize,
            primaryColor: primaryColor
        )
        .onAppear {
            ErrorHandler.shared.log("AnimatedPixelArtView appeared, starting animation", level: .debug)
            startAnimation()
        }
        .onDisappear {
            ErrorHandler.shared.log("AnimatedPixelArtView disappeared, stopping animation", level: .debug)
            stopAnimation()
        }
        .withErrorHandling(context: "AnimatedPixelArtView")
    }
    
    private func startAnimation() {
        // Cancel any existing timer first
        stopAnimation()
        
        guard !frames.isEmpty else {
            ErrorHandler.shared.recordError("Cannot start animation with empty frames", context: "AnimatedPixelArtView")
            return
        }
        
        // Start a new timer to update the frame
        timer = Timer.scheduledTimer(withTimeInterval: frameRate, repeats: true) { _ in
            withAnimation {
                currentFrameIndex = (currentFrameIndex + 1) % frames.count
            }
        }
    }
    
    private func stopAnimation() {
        timer?.invalidate()
        timer = nil
    }
}

// Use ColorPixelArtView from CowboyPixelArt.swift instead of redefining it here

#Preview {
    VStack(spacing: 20) {
        // Default skull
        PixelArtView_Bool(
            grid: [
                [false, true, true, true, true, true, true, false],
                [true, true, true, true, true, true, true, true],
                [true, false, false, true, true, false, false, true],
                [true, true, true, true, true, true, true, true],
                [false, true, true, false, false, true, true, false],
                [false, true, false, true, true, false, true, false],
                [false, false, true, true, true, true, false, false],
                [false, false, false, true, true, false, false, false]
            ],
            pixelSize: 10,
            onColor: .white,
            offColor: .black
        )
        .frame(width: 80, height: 80)
        
        // Custom colored skull
        PixelArtView_Bool(
            grid: [
                [false, true, true, true, true, true, true, false],
                [true, true, true, true, true, true, true, true],
                [true, false, false, true, true, false, false, true],
                [true, true, true, true, true, true, true, true],
                [false, true, true, false, false, true, true, false],
                [false, true, false, true, true, false, true, false],
                [false, false, true, true, true, true, false, false],
                [false, false, false, true, true, false, false, false]
            ],
            pixelSize: 8,
            onColor: .red,
            offColor: .black
        )
        .frame(width: 64, height: 64)
        
        // Custom pixel art (simple face)
        PixelArtView_Bool(
            grid: [
                [false, false, true, true, true, true, false, false],
                [false, true, false, false, false, false, true, false],
                [true, false, true, false, false, true, false, true],
                [true, false, false, false, false, false, false, true],
                [true, false, true, false, false, true, false, true],
                [true, false, false, true, true, false, false, true],
                [false, true, false, false, false, false, true, false],
                [false, false, true, true, true, true, false, false]
            ],
            pixelSize: 10,
            onColor: .green,
            offColor: .clear
        )
    }
    .padding()
    .background(Color.black)
}

// Use CowboyAnimationView from CowboyAnimationView.swift instead of redefining it here

// Preview for CowboyAnimationView
#Preview {
    CowboyAnimationView()
}

@MainActor
struct CowboyHatView: View {
    var foregroundColor: Color
    var backgroundColor: Color
    
    // Simple cowboy hat pixel art pattern
    private let pixelPattern = [
        [0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0],
        [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0],
        [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0],
        [0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0],
        [0, 0, 0, 1, 1, 0, 1, 0, 1, 1, 0, 0, 0],
        [0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 1, 0, 0],
        [0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0],
        [0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0],
        [0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0],
        [0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0]
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<pixelPattern.count, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<pixelPattern[row].count, id: \.self) { col in
                        Rectangle()
                            .fill(pixelPattern[row][col] == 1 ? foregroundColor : backgroundColor)
                            .frame(width: 4, height: 4)
                    }
                }
            }
        }
    }
}

#Preview {
    ZStack {
        Color.black
        CowboyHatView(foregroundColor: Color.brown, backgroundColor: .clear)
            .frame(width: 100, height: 100)
    }
}

// Keep only one preview provider for PixelArtView_Bool
#Preview {
    PixelArtView_Bool(
        grid: [
            [false, false, true, true, true, true, false, false],
            [false, true, false, false, false, false, true, false],
            [true, false, true, false, false, true, false, true],
            [true, false, false, false, false, false, false, true],
            [true, false, true, false, false, true, false, true],
            [true, false, false, true, true, false, false, true],
            [false, true, false, false, false, false, true, false],
            [false, false, true, true, true, true, false, false]
        ],
        pixelSize: 10,
        onColor: Color.green,
        offColor: Color.clear
    )
}
