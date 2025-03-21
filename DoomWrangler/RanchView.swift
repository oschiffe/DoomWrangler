import SwiftUI

@MainActor
struct RanchView: View {
    @ObservedObject var ranchSystem: RanchSystem
    @State private var isEditingName = false
    @State private var editedName = ""
    @State private var selectedItem: RanchItem? = nil
    @State private var showingItemDetail = false
    
    // Grid layout configuration
    private let columns = [
        GridItem(.adaptive(minimum: 100, maximum: 120), spacing: 15)
    ]
    
    var body: some View {
        ZStack {
            // Western background
            WesternBackgroundGenerator(width: Int(UIScreen.main.bounds.width), height: Int(UIScreen.main.bounds.height), extraItems: true)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Ranch header
                    VStack(spacing: 10) {
                        // Ranch name with edit button
                        HStack {
                            if isEditingName {
                                TextField("Ranch Name", text: $editedName)
                                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(Color.black.opacity(0.6))
                                    .cornerRadius(8)
                                
                                Button(action: {
                                    ranchSystem.ranchName = editedName
                                    ranchSystem.saveData()
                                    isEditingName = false
                                }) {
                                    Text("Save")
                                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color(hex: "8B4513"))
                                        .cornerRadius(5)
                                }
                            } else {
                                Text(ranchSystem.ranchName)
                                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(hex: "FFD700"))
                                    .shadow(color: .black, radius: 2)
                                
                                Button(action: {
                                    editedName = ranchSystem.ranchName
                                    isEditingName = true
                                }) {
                                    Image(systemName: "pencil")
                                        .foregroundColor(.white)
                                        .padding(5)
                                        .background(Color.black.opacity(0.6))
                                        .clipShape(Circle())
                                }
                            }
                        }
                        
                        // Ranch stats
                        HStack(spacing: 15) {
                            VStack {
                                Text("LEVEL")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                                
                                Text("\(ranchSystem.level)")
                                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(hex: "FFD700"))
                            }
                            .padding(.vertical, 5)
                            .padding(.horizontal, 10)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(8)
                            
                            VStack {
                                Text("POINTS")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                                
                                Text("\(ranchSystem.points)")
                                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(hex: "FFD700"))
                            }
                            .padding(.vertical, 5)
                            .padding(.horizontal, 10)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(8)
                            
                            VStack {
                                Text("STREAK")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                                
                                Text("\(ranchSystem.streakDays) DAYS")
                                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(hex: "FFD700"))
                            }
                            .padding(.vertical, 5)
                            .padding(.horizontal, 10)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(8)
                        }
                    }
                    .padding()
                    .background(Color(hex: "291D2B").opacity(0.8))
                    .cornerRadius(15)
                    
                    // Ranch items
                    VStack(alignment: .leading, spacing: 15) {
                        Text("YOUR RANCH")
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        // Item grid or empty state
                        if ranchSystem.items.isEmpty {
                            VStack(spacing: 15) {
                                Text("No items yet!")
                                    .font(.system(size: 18, weight: .medium, design: .monospaced))
                                    .foregroundColor(.white)
                                
                                Text("Earn points by reducing screen time")
                                    .font(.system(size: 14, design: .monospaced))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                
                                if let cowGrid = RanchItemArt.getArtForType(.cow) {
                                    PixelArtView(
                                        pixelGrid: cowGrid,
                                        pixelSize: 5,
                                        primaryColor: .white,
                                        secondaryColor: .black
                                    )
                                    .frame(width: 60, height: 60)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.black.opacity(0.5))
                            .cornerRadius(10)
                        } else {
                            // Inline the RanchGridView functionality 
                            ScrollView {
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 80, maximum: 100), spacing: 10)], spacing: 15) {
                                    ForEach(ranchSystem.getDisplayItems()) { item in
                                        VStack {
                                            if let pixelGrid = RanchItemArt.getArtForType(item.type) {
                                                PixelArtView(
                                                    pixelGrid: pixelGrid,
                                                    pixelSize: 5,
                                                    primaryColor: item.type.primaryColor,
                                                    secondaryColor: item.type.secondaryColor
                                                )
                                            } else {
                                                // Fallback if no art is available
                                                Rectangle()
                                                    .fill(item.type.primaryColor)
                                                    .frame(width: 50, height: 50)
                                            }
                                            
                                            Text(item.name)
                                                .font(.caption)
                                                .lineLimit(1)
                                        }
                                        .frame(width: 5 * 12)
                                        .padding(5)
                                        .background(Color(.systemBackground))
                                        .cornerRadius(8)
                                        .shadow(radius: 2)
                                        .onTapGesture {
                                            selectedItem = item
                                            showingItemDetail = true
                                        }
                                    }
                                }
                                .padding()
                            }
                            .background(
                                WesternBackgroundGenerator(width: 400, height: 600, extraItems: false)
                                    .opacity(0.3)
                            )
                        }
                    }
                    .padding()
                    .background(Color(hex: "291D2B").opacity(0.8))
                    .cornerRadius(15)
                    
                    // Tips section
                    VStack(alignment: .leading, spacing: 15) {
                        Text("RANCH TIPS")
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                        
                        TipRow(
                            iconName: "hourglass",
                            text: "Limit screen time to earn daily points"
                        )
                        
                        TipRow(
                            iconName: "calendar",
                            text: "Maintain a streak for bonus points"
                        )
                        
                        TipRow(
                            iconName: "gamecontroller",
                            text: "Play mini-games for extra points"
                        )
                        
                        TipRow(
                            iconName: "star",
                            text: "Next unlock: \(nextMilestoneText)"
                        )
                    }
                    .padding()
                    .background(Color(hex: "291D2B").opacity(0.8))
                    .cornerRadius(15)
                }
                .padding()
            }
        }
        .sheet(isPresented: $showingItemDetail) {
            if let item = selectedItem {
                RanchItemDetailView(item: item, onClose: {
                    showingItemDetail = false
                })
            }
        }
    }
    
    // Helper to determine next milestone
    private var nextMilestoneText: String {
        let sortedTypes = RanchItemType.allCases.sorted { $0.unlockRequirement < $1.unlockRequirement }
        
        for type in sortedTypes {
            if !ranchSystem.items.contains(where: { $0.type == type }) {
                return "\(type.rawValue) at \(type.unlockRequirement) points"
            }
        }
        
        return "All items unlocked!"
    }
}

// Ranch item view with pixel art
@MainActor
struct RanchItemView: View {
    let item: RanchItem
    
    var body: some View {
        VStack {
            // Frame for the item
            ZStack {
                // Background frame
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: "8B4513"))
                    .frame(width: 100, height: 100)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(hex: "FFD700"), lineWidth: 2)
                    )
                
                // Item pixel art
                if let grid = RanchItemArt.getArtForType(item.type) {
                    ColorPixelArtView(pixelGrid: grid, pixelSize: 4)
                        .frame(width: 80, height: 80)
                }
                
                // Level indicator
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Text("Lv.\(item.level)")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(4)
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(5)
                            .padding(5)
                    }
                }
                .frame(width: 100, height: 100)
            }
            
            // Item name
            Text(item.type.rawValue)
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundColor(.white)
                .lineLimit(1)
        }
    }
}

// Detail view for ranch items
@MainActor
struct RanchItemDetailView: View {
    let item: RanchItem
    let onClose: () -> Void
    
    var body: some View {
        ZStack {
            // Background
            Color(hex: "291D2B")
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header with close button
                HStack {
                    Text(item.type.rawValue)
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(hex: "FFD700"))
                    
                    Spacer()
                    
                    Button(action: onClose) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                }
                
                // Item pixel art
                if let grid = RanchItemArt.getArtForType(item.type) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color(hex: "8B4513"))
                            .frame(width: 200, height: 200)
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(Color(hex: "FFD700"), lineWidth: 3)
                            )
                        
                        PixelArtView(
                            pixelGrid: grid,
                            pixelSize: 8,
                            primaryColor: item.type.primaryColor,
                            secondaryColor: item.type.secondaryColor
                        )
                        .frame(width: 160, height: 160)
                    }
                }
                
                // Item description
                Text(item.type.description)
                    .font(.system(size: 16, design: .monospaced))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(10)
                
                // Item stats
                VStack(spacing: 15) {
                    HStack {
                        Text("Level:")
                            .font(.system(size: 16, weight: .medium, design: .monospaced))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(item.level)")
                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: "FFD700"))
                    }
                    
                    HStack {
                        Text("Acquired:")
                            .font(.system(size: 16, weight: .medium, design: .monospaced))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text(formatDate(item.dateAcquired))
                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: "FFD700"))
                    }
                }
                .padding()
                .background(Color.black.opacity(0.5))
                .cornerRadius(10)
                
                Spacer()
            }
            .padding()
        }
    }
    
    // Format date for display
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// Row view for tips
@MainActor
struct TipRow: View {
    let iconName: String
    let text: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: iconName)
                .font(.system(size: 18))
                .foregroundColor(Color(hex: "FFD700"))
                .frame(width: 24, height: 24)
            
            Text(text)
                .font(.system(size: 14, design: .monospaced))
                .foregroundColor(.white)
            
            Spacer()
        }
    }
}

struct RanchView_Previews: PreviewProvider {
    static var previews: some View {
        RanchView(ranchSystem: RanchSystem())
    }
} 