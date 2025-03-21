import SwiftUI

@MainActor
struct StatsView: View {
    @ObservedObject var screenTimeManager: ScreenTimeManager
    @ObservedObject var ranchSystem: RanchSystem
    
    @State private var selectedTimeFrame: TimeFrame = .today
    @State private var showingRewardAnimation = false
    
    enum TimeFrame: String, CaseIterable {
        case today = "Today"
        case week = "Week"
        case month = "Month"
        case allTime = "All Time"
    }
    
    var body: some View {
        ZStack {
            // Western-themed background
            WesternBackgroundGenerator(extraItems: true)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 20) {
                // Title with pixel art decoration
                HStack {
                    ColorPixelArtView(pixelGrid: RanchItemArt.getArtForType(.cow) ?? PixelGrid.cowboy8x8_standing, pixelSize: 2)
                        .frame(width: 80, height: 80)
                    
                    Text("STATS CORRAL")
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.yellow)
                    
                    ColorPixelArtView(pixelGrid: RanchItemArt.getArtForType(.cow) ?? PixelGrid.cowboy8x8_standing, pixelSize: 2)
                        .frame(width: 80, height: 80)
                        .scaleEffect(x: -1, y: 1) // Flipped to face inward
                }
                .padding(.top, 10)
                
                // Time frame selector
                HStack {
                    ForEach(TimeFrame.allCases, id: \.self) { timeFrame in
                        Button(action: {
                            selectedTimeFrame = timeFrame
                        }) {
                            Text(timeFrame.rawValue)
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundColor(selectedTimeFrame == timeFrame ? .white : Color(hex: "FFD700").opacity(0.6))
                                .padding(.horizontal, 15)
                                .padding(.vertical, 8)
                                .background(
                                    selectedTimeFrame == timeFrame ?
                                        Color(hex: "8B4513") :
                                        Color(hex: "8B4513").opacity(0.3)
                                )
                                .cornerRadius(2)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 2)
                                        .stroke(Color(hex: "FFD700"), lineWidth: 1)
                                )
                        }
                    }
                }
                .padding(.vertical, 5)
                
                // Stats cards with pixel art styling
                ScrollView {
                    VStack(spacing: 16) {
                        // Screen time card
                        StatCard(
                            title: "SCREEN TIME",
                            value: formatScreenTime(for: selectedTimeFrame),
                            icon: {
                                ColorPixelArtView(
                                    pixelGrid: PixelGrid.tumbleweed,
                                    pixelSize: 3
                                )
                                .frame(width: 50, height: 50)
                            }
                        )
                        
                        // Ranch points card
                        StatCard(
                            title: "RANCH POINTS",
                            value: String(getPoints(for: selectedTimeFrame)),
                            icon: {
                                ColorPixelArtView(
                                    pixelGrid: PixelGrid.ranchCow,
                                    pixelSize: 3
                                )
                                .frame(width: 50, height: 50)
                            }
                        )
                        
                        // Daily streak card
                        StatCard(
                            title: "STREAK DAYS",
                            value: "\(ranchSystem.streakDays) days",
                            icon: {
                                ColorPixelArtView(
                                    pixelGrid: PixelGrid.ranchHorse,
                                    pixelSize: 3
                                )
                                .frame(width: 50, height: 50)
                            }
                        )
                        
                        // Total items collected card
                        StatCard(
                            title: "ITEMS COLLECTED",
                            value: "\(ranchSystem.items.count)",
                            icon: {
                                ColorPixelArtView(
                                    pixelGrid: PixelGrid.ranchCow,
                                    pixelSize: 3
                                )
                                .frame(width: 50, height: 50)
                            }
                        )
                        
                        // Apps tracked card
                        StatCard(
                            title: "APPS TRACKED",
                            value: "\(screenTimeManager.selectedApps.applicationTokens.count)",
                            icon: {
                                ColorPixelArtView(
                                    pixelGrid: PixelGrid.ranchFence,
                                    pixelSize: 3
                                )
                                .frame(width: 50, height: 50)
                            }
                        )
                    }
                    .padding()
                }
                .background(Color.black.opacity(0.4))
                .cornerRadius(15)
                .padding(.horizontal)
                
                // Reward button with pixel art styling
                Button(action: {
                    showRewardAnimation()
                }) {
                    HStack {
                        Text("CLAIM DAILY REWARD")
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                        
                        ColorPixelArtView(
                            pixelGrid: PixelGrid.ranchChicken,
                            pixelSize: 2
                        )
                        .frame(width: 40, height: 40)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "8B4513"))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(hex: "FFD700"), lineWidth: 2)
                    )
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
                .disabled(hasClaimedDailyReward())
                .opacity(hasClaimedDailyReward() ? 0.5 : 1.0)
            }
        }
        .overlay(
            ZStack {
                if showingRewardAnimation {
                    Color.black.opacity(0.7)
                        .edgesIgnoringSafeArea(.all)
                        .onTapGesture {
                            showingRewardAnimation = false
                        }
                    
                    VStack(spacing: 20) {
                        Text("REWARD CLAIMED!")
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: "FFD700"))
                        
                        ColorPixelArtView(
                            pixelGrid: PixelGrid.ranchCow,
                            pixelSize: 4
                        )
                        .frame(width: 150, height: 150)
                        
                        Text("+50 RANCH POINTS")
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                        
                        Button(action: {
                            showingRewardAnimation = false
                        }) {
                            Text("YEEHAW!")
                                .font(.system(size: 18, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                                .padding()
                                .frame(width: 200)
                                .background(Color(hex: "8B4513"))
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color(hex: "FFD700"), lineWidth: 2)
                                )
                        }
                    }
                    .padding(30)
                    .background(Color(hex: "291D2B"))
                    .cornerRadius(15)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color(hex: "FFD700"), lineWidth: 3)
                    )
                    .shadow(color: .black.opacity(0.7), radius: 20, x: 0, y: 0)
                    .transition(.scale)
                }
            }
            .animation(.spring(), value: showingRewardAnimation)
        )
    }
    
    // Format screen time based on the selected time frame
    private func formatScreenTime(for timeFrame: TimeFrame) -> String {
        let minutes: Int
        
        switch timeFrame {
        case .today:
            minutes = Int(screenTimeManager.currentUsageTime / 60)
        case .week:
            minutes = Int(screenTimeManager.currentUsageTime / 60) * 7 // Simplified example
        case .month:
            minutes = Int(screenTimeManager.currentUsageTime / 60) * 30 // Simplified example
        case .allTime:
            minutes = Int(screenTimeManager.currentUsageTime / 60) * 60 // Simplified example
        }
        
        if minutes < 60 {
            return "\(minutes) mins"
        } else {
            let hours = minutes / 60
            let remainingMinutes = minutes % 60
            return "\(hours)h \(remainingMinutes)m"
        }
    }
    
    // Get points based on the selected time frame
    private func getPoints(for timeFrame: TimeFrame) -> Int {
        switch timeFrame {
        case .today:
            return 50 // Example value
        case .week:
            return 250 // Example value
        case .month:
            return 1200 // Example value
        case .allTime:
            return ranchSystem.points
        }
    }
    
    // Check if the user has already claimed their daily reward
    private func hasClaimedDailyReward() -> Bool {
        if let lastClaimed = UserDefaults.standard.object(forKey: "lastRewardClaimDate") as? Date {
            return Calendar.current.isDateInToday(lastClaimed)
        }
        return false
    }
    
    // Show reward animation and add points
    private func showRewardAnimation() {
        showingRewardAnimation = true
        ranchSystem.addPoints(50, reason: "Daily reward")
        UserDefaults.standard.set(Date(), forKey: "lastRewardClaimDate")
    }
}

// Card for displaying a single stat
struct StatCard: View {
    let title: String
    let value: String
    let icon: () -> AnyView
    
    init(title: String, value: String, icon: @escaping () -> some View) {
        self.title = title
        self.value = value
        self.icon = { AnyView(icon()) }
    }
    
    var body: some View {
        HStack(spacing: 15) {
            // Icon
            icon()
                .frame(width: 50, height: 50)
            
            VStack(alignment: .leading, spacing: 5) {
                // Title
                Text(title)
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundColor(Color(hex: "FFD700"))
                
                // Value
                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(hex: "291D2B"))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(hex: "8B4513"), lineWidth: 2)
        )
    }
}

// Preview provider
@MainActor
struct StatsView_Previews: PreviewProvider {
    static var previews: some View {
        StatsView(
            screenTimeManager: ScreenTimeManager.shared,
            ranchSystem: RanchSystem()
        )
    }
} 