import SwiftUI

struct PixelArtShowcaseView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                Text("Pixel Art Showcase")
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                
                // Ranch animals section
                VStack(spacing: 15) {
                    Text("Ranch Animals")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 20) {
                        animalCard(type: .cow, name: "Bessie")
                        animalCard(type: .horse, name: "Thunder")
                        animalCard(type: .chicken, name: "Clucky")
                    }
                    
                    HStack(spacing: 20) {
                        animalCard(type: .pig, name: "Porky")
                        animalCard(type: .sheep, name: "Woolly")
                    }
                }
                .padding()
                .background(Color.black.opacity(0.5))
                .cornerRadius(15)
                
                // Ranch buildings section
                VStack(spacing: 15) {
                    Text("Ranch Buildings")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 20) {
                        buildingCard(type: .barn, name: "Big Red")
                        buildingCard(type: .windmill, name: "Windy")
                        buildingCard(type: .fence, name: "Border")
                    }
                }
                .padding()
                .background(Color.black.opacity(0.5))
                .cornerRadius(15)
                
                // Color variations
                VStack(spacing: 15) {
                    Text("Color Variations")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    
                    if let cowGrid = RanchItemArt.getArtForType(.cow) {
                        HStack(spacing: 20) {
                            colorVariation(grid: cowGrid, primary: .white, secondary: .black, name: "Classic")
                            colorVariation(grid: cowGrid, primary: .brown, secondary: .black, name: "Brown")
                            colorVariation(grid: cowGrid, primary: .red, secondary: .black, name: "Red")
                        }
                    }
                }
                .padding()
                .background(Color.black.opacity(0.5))
                .cornerRadius(15)
            }
            .padding()
        }
        .background(
            WesternBackgroundGenerator(width: 400, height: 800, extraItems: true)
                .ignoresSafeArea()
        )
    }
    
    // Helper function to create animal cards
    private func animalCard(type: RanchItemType, name: String) -> some View {
        VStack {
            if let grid = RanchItemArt.getArtForType(type) {
                PixelArtView(
                    pixelGrid: grid,
                    pixelSize: 6,
                    primaryColor: type.primaryColor,
                    secondaryColor: type.secondaryColor
                )
                .frame(width: 80, height: 80)
            }
            
            Text(name)
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundColor(.white)
        }
        .padding()
        .background(Color(hex: "8B4513"))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(hex: "FFD700"), lineWidth: 2)
        )
    }
    
    // Helper function to create building cards
    private func buildingCard(type: RanchItemType, name: String) -> some View {
        VStack {
            if let grid = RanchItemArt.getArtForType(type) {
                PixelArtView(
                    pixelGrid: grid,
                    pixelSize: 6,
                    primaryColor: type.primaryColor,
                    secondaryColor: type.secondaryColor
                )
                .frame(width: 80, height: 80)
            }
            
            Text(name)
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundColor(.white)
        }
        .padding()
        .background(Color(hex: "291D2B"))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(hex: "FFD700"), lineWidth: 2)
        )
    }
    
    // Helper function to create color variations
    private func colorVariation(grid: PixelGrid, primary: Color, secondary: Color, name: String) -> some View {
        VStack {
            PixelArtView(
                pixelGrid: grid,
                pixelSize: 6,
                primaryColor: primary,
                secondaryColor: secondary
            )
            .frame(width: 80, height: 80)
            
            Text(name)
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundColor(.white)
        }
        .padding()
        .background(Color.gray.opacity(0.3))
        .cornerRadius(10)
    }
}

struct PixelArtShowcaseView_Previews: PreviewProvider {
    static var previews: some View {
        PixelArtShowcaseView()
    }
} 