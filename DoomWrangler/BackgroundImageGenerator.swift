import SwiftUI
import UIKit

/// This utility converts our SwiftUI background generator into a UIImage and provides functions to save to assets
struct BackgroundImageGenerator {
    
    /// Generate a UIImage from our WesternBackgroundGenerator
    static func generateWesternBackgroundImage(width: CGFloat = 1024, height: CGFloat = 768) -> UIImage {
        let background = WesternBackgroundGenerator(width: Int(width/4), height: Int(height/4))
            .frame(width: width, height: height)
        
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height))
        return renderer.image { context in
            // Convert SwiftUI view to UIView and render it
            let controller = UIHostingController(rootView: background)
            controller.view.frame = CGRect(x: 0, y: 0, width: width, height: height)
            controller.view.drawHierarchy(in: controller.view.bounds, afterScreenUpdates: true)
        }
    }
    
    /// Save image to app's Documents directory for testing/debugging
    static func saveToDocuments() -> URL? {
        let image = generateWesternBackgroundImage()
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileName = "westernBackground.png"
        let fileURL = documentsDirectory.appendingPathComponent(fileName)
        
        if let data = image.pngData() {
            do {
                try data.write(to: fileURL)
                print("Background saved to: \(fileURL.path)")
                return fileURL
            } catch {
                print("Error saving background: \(error)")
                return nil
            }
        }
        return nil
    }
    
    /// Display instructions about adding the image to assets
    static func instructions() -> String {
        """
        To add the western background to your app:
        
        1. Run BackgroundImageGenerator.saveToDocuments() in a playground or from your app's code
        2. Locate the saved image in the app's Documents directory
        3. Drag it into your Assets.xcassets folder in Xcode
        4. Name it "westernBackground"
        
        Alternatively, you can use the WesternBackgroundGenerator view directly in your SwiftUI views without saving to assets.
        """
    }
    
    /// Generate and save western background images at different scales
    static func generateWesternBackgroundImages() {
        generateImage(scale: 1)
        generateImage(scale: 2)
        generateImage(scale: 3)
        
        print("Generated western background images for assets")
    }
    
    private static func generateImage(scale: Int) {
        let width = 1080 * scale
        let height = 1920 * scale
        
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height))
        let image = renderer.image { context in
            // Create a gradient background
            let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [
                    UIColor(red: 0.16, green: 0.11, blue: 0.17, alpha: 1).cgColor, // Dark purple
                    UIColor(red: 0.33, green: 0.22, blue: 0.28, alpha: 1).cgColor, // Purple
                    UIColor(red: 0.6, green: 0.31, blue: 0.31, alpha: 1).cgColor,  // Dark red
                    UIColor(red: 0.84, green: 0.45, blue: 0.33, alpha: 1).cgColor, // Orange
                    UIColor(red: 0.95, green: 0.74, blue: 0.47, alpha: 1).cgColor  // Light yellow
                ] as CFArray,
                locations: [0, 0.2, 0.4, 0.6, 0.8]
            )!
            
            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: height),
                options: []
            )
            
            // Draw a sun
            let sunSize = CGFloat(width) * 0.2
            let sunX = CGFloat(width) * 0.75
            let sunY = CGFloat(height) * 0.3
            
            context.cgContext.setFillColor(UIColor(red: 1.0, green: 0.84, blue: 0.33, alpha: 1.0).cgColor)
            context.cgContext.fillEllipse(in: CGRect(
                x: sunX - sunSize/2,
                y: sunY - sunSize/2,
                width: sunSize,
                height: sunSize
            ))
            
            // Draw mountains
            context.cgContext.setFillColor(UIColor(red: 0.16, green: 0.11, blue: 0.17, alpha: 1).cgColor)
            let mountainPath = UIBezierPath()
            mountainPath.move(to: CGPoint(x: 0, y: CGFloat(height) * 0.6))
            mountainPath.addLine(to: CGPoint(x: CGFloat(width) * 0.2, y: CGFloat(height) * 0.5))
            mountainPath.addLine(to: CGPoint(x: CGFloat(width) * 0.3, y: CGFloat(height) * 0.55))
            mountainPath.addLine(to: CGPoint(x: CGFloat(width) * 0.5, y: CGFloat(height) * 0.45))
            mountainPath.addLine(to: CGPoint(x: CGFloat(width) * 0.7, y: CGFloat(height) * 0.55))
            mountainPath.addLine(to: CGPoint(x: CGFloat(width) * 0.9, y: CGFloat(height) * 0.5))
            mountainPath.addLine(to: CGPoint(x: CGFloat(width), y: CGFloat(height) * 0.55))
            mountainPath.addLine(to: CGPoint(x: CGFloat(width), y: CGFloat(height) * 0.7))
            mountainPath.addLine(to: CGPoint(x: 0, y: CGFloat(height) * 0.7))
            mountainPath.close()
            mountainPath.fill()
            
            // Draw ground
            context.cgContext.setFillColor(UIColor(red: 0.55, green: 0.37, blue: 0.2, alpha: 1).cgColor)
            context.cgContext.fill(CGRect(
                x: 0, 
                y: CGFloat(height) * 0.7, 
                width: CGFloat(width), 
                height: CGFloat(height) * 0.3
            ))
        }
        
        // Save image to file
        if let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let filename = "westernBackground\(scale > 1 ? "@\(scale)x" : "").png"
            let fileURL = documentsPath.appendingPathComponent(filename)
            
            if let data = image.pngData() {
                try? data.write(to: fileURL)
                print("Saved \(filename) to documents directory")
                print("Path: \(fileURL.path)")
            }
        }
    }
}

// Preview for the generator
struct BackgroundImageGenerator_Previews: PreviewProvider {
    static var previews: some View {
        WesternBackgroundGenerator()
            .frame(width: 320, height: 200)
            .previewLayout(.sizeThatFits)
    }
} 