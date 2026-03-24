//
//  ContentView.swift
//  DoomWrangler
//
//  Created by Owen Schifferli on 3/16/25.
//

import SwiftUI
import FamilyControls
import UIKit

// Enum to define tab sections of the app
enum Tab {
    case screening
    case ranch
    case stats
    case settings
}

@MainActor
struct ContentView: View {
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    @EnvironmentObject var ranchSystem: RanchSystem
    @EnvironmentObject var statsSystem: StatsSystem
    
    @AppStorage("firstLaunch") private var firstLaunch = true
    @State private var showCowboyAnimation = false
    @State private var selectedTab: Tab = .screening
    @State private var showOnboarding = false
    @State private var showingTestMiniGame = false
    @State private var showAppSelection = false
    @State private var showSuccessPopup = false
    @State private var latestEventSummary: String = "No monitoring events yet."
    @State private var goalMinutes: Double = 120
    
    var body: some View {
        ZStack {
            // Background
            WesternBackgroundGenerator()
                .edgesIgnoringSafeArea(.all)
                .onAppear {
                    ErrorHandler.shared.log("Loading WesternBackgroundGenerator", level: .debug)
                }
            
            VStack {
                // Header with cowboy hat decoration and title
                HStack {
                    Spacer()
                    
                    VStack {
                        PixelArtView(
                            pixelGrid: PixelGrid.cowboyHat,
                            pixelSize: 5,
                            primaryColor: .brown
                        )
                        .frame(width: 100, height: 50)
                        .onAppear {
                            ErrorHandler.shared.log("Loading PixelArtView for cowboy hat", level: .debug)
                        }
                        
                        Text("DoomWrangler")
                            .font(.system(size: 28, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 2)
                    }
                    
                    Spacer()
                }
                .padding(.top, 20)
                
                // Tab View
                TabView(selection: $selectedTab) {
                    // Home Tab
                    VStack {
                        Spacer()
                        
                        // Showcase the MicroCowboyView above the title
                        Group {
                            // Header with title and cowboy hat
                            VStack(spacing: 5) {
                                // Showcase the MicroCowboyView above the title
                                if showCowboyAnimation {
                                    MicroCowboyView(pixelSize: 12)
                                        .padding(.bottom, 10)
                                }
                                
                                Text("DoomWrangler")
                                    .font(.custom("Western", size: 32))
                                    .foregroundColor(.primary)
                            }
                        }
                        .padding()
                        
                        Text("Monitor your app usage")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(10)

                        VStack(spacing: 8) {
                            Text(screenTimeManager.stateMessage)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(statusColor(for: screenTimeManager.monitorState))
                            Text("Apps selected: \(screenTimeManager.selectedApps.count)  |  Goal: \(Int(screenTimeManager.dailyGoal / 60)) min")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                            Text(latestEventSummary)
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(.white.opacity(0.75))
                                .multilineTextAlignment(.center)
                        }
                        .padding(10)
                        .background(Color.black.opacity(0.45))
                        .cornerRadius(10)
                        
                        Button(action: {
                            if screenTimeManager.isMonitoringActive {
                                ErrorHandler.shared.log("Stop Monitoring button tapped", level: .info)
                                screenTimeManager.stopMonitoringFlow()
                            } else {
                                ErrorHandler.shared.log("Start Monitoring button tapped", level: .info)
                                screenTimeManager.startMonitoringFlow()
                            }
                            refreshLatestEventSummary()
                        }) {
                            Text(screenTimeManager.isMonitoringActive ? "Pause Monitoring" : "Wrangle Your Scroll, Partner!")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .padding()
                                .background(
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(screenTimeManager.isMonitoringActive ? Color(hex: "8B0000") : Color(hex: "8B4513"))
                                        RoundedRectangle(cornerRadius: 10)
                                            .strokeBorder(screenTimeManager.isMonitoringActive ? Color(hex: "CD5C5C") : Color(hex: "CD853F"), lineWidth: 2)
                                    }
                                )
                                .shadow(color: .black.opacity(0.3), radius: 3, x: 1, y: 2)
                        }
                        .padding()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Daily Goal: \(Int(goalMinutes)) min")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                            Slider(value: $goalMinutes, in: 5...360, step: 5)
                                .tint(Color(hex: "CD853F"))
                            Button("Save Goal") {
                                screenTimeManager.setDailyGoal(minutes: Int(goalMinutes))
                                refreshLatestEventSummary()
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(Color.black.opacity(0.35))
                            .cornerRadius(8)
                        }
                        .padding(.horizontal)
                        
                        // Add test button in debug builds
                        #if DEBUG
                        Button(action: {
                            ErrorHandler.shared.log("Test mini game button tapped", level: .debug)
                            showingTestMiniGame = true
                        }) {
                            Text("Test Mini Game")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.gray)
                                .cornerRadius(10)
                        }
                        .padding(.bottom)
                        #endif
                        
                        Spacer()
                    }
                    .tabItem {
                        Image(systemName: "house.fill")
                        Text("Home")
                    }
                    .tag(0)
                    
                    // Ranch Tab
                    RanchView(ranchSystem: ranchSystem)
                    .tabItem {
                        Image(systemName: "house")
                        Text("Ranch")
                    }
                    .tag(1)
                    
                    // Stats Tab
                    StatsView(screenTimeManager: screenTimeManager, ranchSystem: ranchSystem, statsSystem: statsSystem)
                    .tabItem {
                        Image(systemName: "chart.bar.fill")
                        Text("Stats")
                    }
                    .tag(2)
                    
                    // Settings Tab
                    VStack {
                        Spacer()
                        
                        Text("Settings")
                            .font(.custom("Western", size: 28))
                            .foregroundColor(.white)
                            .padding()
                        
                        Button(action: {
                            ErrorHandler.shared.log("App Selection button tapped", level: .debug)
                            showAppSelection = true
                        }) {
                            Text("Select Apps to Monitor")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .padding()
                                .background(
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color(hex: "8B4513")) // Saddle Brown
                                        RoundedRectangle(cornerRadius: 10)
                                            .strokeBorder(Color(hex: "CD853F"), lineWidth: 2) // Peru (lighter brown)
                                    }
                                )
                                .shadow(color: .black.opacity(0.3), radius: 3, x: 1, y: 2)
                        }
                        .padding()
                        
                        Button(action: {
                            ErrorHandler.shared.log("Reset settings button tapped", level: .info)
                            screenTimeManager.resetSettings()
                        }) {
                            Text("Reset Yer Settings, Pardner")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .padding()
                                .background(
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color(hex: "8B0000")) // Dark red
                                        RoundedRectangle(cornerRadius: 10)
                                            .strokeBorder(Color(hex: "CD5C5C"), lineWidth: 2) // Indian Red (lighter)
                                    }
                                )
                                .shadow(color: .black.opacity(0.3), radius: 3, x: 1, y: 2)
                        }
                        .padding()
                        
                        Spacer()
                    }
                    .tabItem {
                        Image(systemName: "gear")
                        Text("Settings")
                    }
                    .tag(3)
                }
                .accentColor(.white)
            }
            .padding()
            
            // Show the cowboy animation sheet when triggered
            if showCowboyAnimation {
                CowboyAnimationView()
                    .transition(.move(edge: .bottom))
                    .zIndex(10) // Ensure it's on top
            }
        }
        .sheet(isPresented: $showingTestMiniGame) {
            TestMiniGameView(onDismiss: {
                showingTestMiniGame = false
            })
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingView {
                firstLaunch = false
                showOnboarding = false
            }
        }
        .sheet(isPresented: $showAppSelection) {
            AppSelectionView(selection: Binding<ActivitySelection?>(
                get: { screenTimeManager.selectedApps },
                set: { if let newValue = $0 { screenTimeManager.selectedApps = newValue } }
            ))
        }
        .onAppear {
            ErrorHandler.shared.log("ContentView appeared", level: .info)
            screenTimeManager.refreshStatus()
            goalMinutes = screenTimeManager.dailyGoal / 60
            showOnboarding = firstLaunch
            
            // Check if we should show the cowboy animation from shared UserDefaults
            checkPendingCowboyAnimation()
            refreshLatestEventSummary()
            
            // Setup notification observers
            setupNotificationObservers()
        }
        .alert("Screen Time Permission Needed", isPresented: $screenTimeManager.shouldShowPermissionAlert) {
            Button("Open Settings") {
                openAppSettings()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text(screenTimeManager.permissionAlertMessage)
        }
        .onDisappear {
            // Remove notification observers
            NotificationCenter.default.removeObserver(self)
        }
        .onChange(of: showAppSelection) { isPresented in
            if !isPresented {
                screenTimeManager.refreshStatus()
                refreshLatestEventSummary()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name.challengeCompleted)) { _ in
            ErrorHandler.shared.log("Challenge completed notification received", level: .info)
            ranchSystem.earnRanchPlanks(10)
            showSuccessPopup = true
            refreshLatestEventSummary()
        }
        .withErrorHandling(context: "ContentView")
    }
    
    // Check if there's a pending cowboy animation request
    private func checkPendingCowboyAnimation() {
        if let userDefaults = UserDefaults(suiteName: AppGroup.identifier),
           userDefaults.bool(forKey: SharedDefaultsKey.shouldShowCowboyAnimation) {
            
            // Only show if it happened in the last 5 minutes
            if let lastTime = userDefaults.object(forKey: SharedDefaultsKey.lastLimitReachedTime) as? TimeInterval {
                let timeSince = Date().timeIntervalSince1970 - lastTime
                if timeSince < 300 { // 5 minutes
                    ErrorHandler.shared.log("Showing pending cowboy animation", level: .debug)
                    
                    // Clear the flag and show animation
                    userDefaults.set(false, forKey: SharedDefaultsKey.shouldShowCowboyAnimation)
                    userDefaults.synchronize()
                    
                    withAnimation {
                        showCowboyAnimation = true
                    }
                    ranchSystem.addPoints(10, reason: "Threshold reached from monitor")
                    MonitoringEventLog.append(kind: "cowboy_animation", message: "Displayed cowboy animation after threshold event.")
                    refreshLatestEventSummary()
                }
            }
        }
    }
    
    // Setup notification observers
    private func setupNotificationObservers() {
        // Add notification observer for showing the cowboy animation
        NotificationCenter.default.addObserver(
            forName: .showCowboyAnimation,
            object: nil,
            queue: .main
        ) { _ in
            print("Received showCowboyAnimation notification")
            Task { @MainActor in
                withAnimation {
                    showCowboyAnimation = true
                }
            }
            refreshLatestEventSummary()
        }
        
        // Add notification observer for dismissing the cowboy animation
        NotificationCenter.default.addObserver(
            forName: .dismissCowboyAnimation,
            object: nil,
            queue: .main
        ) { _ in
            Task { @MainActor in
                withAnimation {
                    showCowboyAnimation = false
                }
            }
            refreshLatestEventSummary()
        }
    }

    private func refreshLatestEventSummary() {
        let latest = MonitoringEventLog.load().last
        latestEventSummary = latest.map { "\($0.kind): \($0.message)" } ?? "No monitoring events yet."
    }

    private func statusColor(for state: MonitorState) -> Color {
        switch state {
        case .monitoring:
            return .green
        case .requestingAuthorization:
            return .yellow
        case .error:
            return .red
        case .needsAppSelection:
            return .orange
        case .idle:
            return .white
        }
    }

    private func openAppSettings() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(settingsUrl)
    }
}

@MainActor
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

// Helper function to format time
func formatTime(seconds: Int) -> String {
    let hours = seconds / 3600
    let minutes = (seconds % 3600) / 60
    
    if hours > 0 {
        return "\(hours)h \(minutes)m"
    } else {
        return "\(minutes)m"
    }
}

// Placeholder background view until we implement the western background
// Removed duplicate PlaceholderBackgroundView - using the one from PlaceholderBackgroundView.swift instead