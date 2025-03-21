import SwiftUI

struct TestMiniGameView: View {
    @StateObject private var ranchSystem = DoomWrangler.RanchSystem()
    @State private var showingGame = false
    @State private var gameCompleted = false
    @State private var lastScore = 0
    @State private var testScreenTime = 30 // Minutes for test notification
    var onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Button(action: {
                    ErrorHandler.shared.log("Dismissing TestMiniGameView", level: .debug)
                    onDismiss()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Text("Test Controls")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(8)
                
                Spacer()
            }
            .padding([.horizontal, .top])
            
            Text("Lasso Mini-Game Test")
                .font(.largeTitle)
                .bold()
            
            if gameCompleted {
                Text("You completed the game with \(lastScore) points!")
                    .font(.title3)
                    .foregroundColor(.green)
                    .padding()
            }
            
            Button("Launch Game") {
                ErrorHandler.shared.log("Launching Lasso mini-game", level: .info)
                showingGame = true
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            // Notification Test Section
            GroupBox {
                VStack(alignment: .leading, spacing: 15) {
                    Button("Test Screen Time Warning") {
                        ErrorHandler.shared.log("Testing screen time warning notification", level: .debug)
                        NotificationHandler.shared.scheduleScreenTimeWarning(timeUsed: testScreenTime)
                    }
                    .buttonStyle(WesternButtonStyle(backgroundColor: Color.brown))
                    
                    Button("Test Break Reminder") {
                        ErrorHandler.shared.log("Testing break reminder notification", level: .debug)
                        NotificationHandler.shared.scheduleBreakReminder(when: Date().addingTimeInterval(5))
                    }
                    .buttonStyle(WesternButtonStyle(backgroundColor: Color.green))
                    
                    Button("Test Time Up Notification") {
                        ErrorHandler.shared.log("Testing time up notification", level: .debug)
                        NotificationHandler.shared.scheduleTimeUpNotification(for: "Instagram")
                    }
                    .buttonStyle(WesternButtonStyle(backgroundColor: Color.red))
                    
                    Button("Test Ranch Reward") {
                        ErrorHandler.shared.log("Testing ranch reward notification", level: .debug)
                        NotificationHandler.shared.scheduleRanchRewardNotification(reward: 10)
                    }
                    .buttonStyle(WesternButtonStyle(backgroundColor: Color.orange))
                }
                .padding()
            } label: {
                Text("Test Notifications")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            .padding(.horizontal)
            
            Text("Ranch Points: \(ranchSystem.points)")
                .font(.title2)
            
            if !ranchSystem.items.isEmpty {
                Text("Ranch Items: \(ranchSystem.items.count)")
                
                VStack(alignment: .leading) {
                    ForEach(ranchSystem.items) { item in
                        Text("- \(item.type.rawValue) (Level \(item.level))")
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(8)
            } else {
                Text("Play the game to earn ranch items!")
                    .italic()
                    .foregroundColor(.gray)
                    .padding()
            }
        }
        .padding()
        .sheet(isPresented: $showingGame) {
            ZStack {
                // Attempt to load the game with error handling
                LassoMiniGame(ranchSystem: ranchSystem)
                    .onDisappear {
                        gameCompleted = true
                        lastScore = ranchSystem.points
                        ErrorHandler.shared.log("Lasso mini-game finished, earned \(ranchSystem.points) points", level: .info)
                        
                        // Schedule a notification about completed challenge
                        if lastScore > 0 {
                            NotificationHandler.shared.scheduleChallengeCompleted(points: lastScore)
                        }
                    }
                
                // Error recovery view that appears if there's an issue
                if ErrorHandler.shared.isInRecoveryMode {
                    VStack {
                        Text("There was an issue with the mini-game.")
                            .font(.headline)
                            .foregroundColor(.red)
                        
                        Button("Dismiss") {
                            ErrorHandler.shared.resetRecoveryMode()
                            showingGame = false
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black.opacity(0.7))
                }
            }
        }
        .onAppear {
            ErrorHandler.shared.log("TestMiniGameView appeared", level: .debug)
        }
        .onDisappear {
            ErrorHandler.shared.log("TestMiniGameView disappeared", level: .debug)
        }
        .withErrorHandling(context: "TestMiniGameView")
    }
}

// Western-styled button
struct WesternButtonStyle: ButtonStyle {
    var backgroundColor: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(backgroundColor)
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(backgroundColor.opacity(0.6), lineWidth: 2)
                }
            )
            .foregroundColor(.white)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .shadow(color: .black.opacity(0.3), radius: 2, x: 1, y: 1)
    }
}

// Preview provider
struct TestMiniGameView_Previews: PreviewProvider {
    static var previews: some View {
        TestMiniGameView(onDismiss: {})
    }
} 