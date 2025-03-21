import SwiftUI

/// A placeholder background view for when the WesternBackgroundGenerator is not available
/// This view provides a simple gradient background with western colors
struct PlaceholderBackgroundView: View {
    // Color palette similar to WesternBackgroundGenerator but simplified
    private let skyColors: [Color] = [
        Color(hex: "291D2B"), // Dark purple (top)
        Color(hex: "533747"), // Purple
        Color(hex: "9A4F50"), // Dark red/pink
        Color(hex: "D77355"), // Orange
        Color(hex: "F2BC79")  // Light yellow (bottom/horizon)
    ]
    
    private let groundColor = Color(hex: "8B5E34") // Medium brown
    
    var body: some View {
        ZStack {
            // Simple gradient background
            LinearGradient(
                gradient: Gradient(colors: skyColors),
                startPoint: .top,
                endPoint: .bottom
            )
            .edgesIgnoringSafeArea(.all)
            
            // Add a simple ground
            VStack {
                Spacer()
                Rectangle()
                    .fill(groundColor)
                    .frame(height: UIScreen.main.bounds.height * 0.3)
                    .edgesIgnoringSafeArea(.bottom)
            }
            
            // Add a simple sun
            Circle()
                .fill(Color(hex: "FFDD55"))
                .frame(width: UIScreen.main.bounds.width * 0.2, height: UIScreen.main.bounds.width * 0.2)
                .position(x: UIScreen.main.bounds.width * 0.7, y: UIScreen.main.bounds.height * 0.3)
        }
    }
}

struct PlaceholderBackgroundView_Previews: PreviewProvider {
    static var previews: some View {
        PlaceholderBackgroundView()
    }
} 