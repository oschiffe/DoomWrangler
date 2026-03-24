//
//  ScreenTimeManager.swift
//  DoomWrangler
//
//  Created for DoomWrangle App
//

import Foundation
import DeviceActivity
import ManagedSettings
import SwiftUI
import UserNotifications
import FamilyControls
import Combine

// Main Screen Time manager class
@MainActor
class ScreenTimeManager: ObservableObject, @unchecked Sendable {
    // Singleton instance
    static let shared = ScreenTimeManager()
    
    // Published properties
    @Published var isMonitoringActive: Bool = false {
        didSet {
            ErrorHandler.shared.log("Monitoring status changed to: \(isMonitoringActive)", level: .info)
            if isMonitoringActive {
                startMonitoring()
            } else {
                stopMonitoring()
            }
        }
    }
    @Published var selectedApps: ActivitySelection = ActivitySelection() {
        didSet {
            ErrorHandler.shared.log("Selected apps updated, count: \(selectedApps.count)", level: .debug)
            saveSettings()
        }
    }
    @Published var currentUsageTime: TimeInterval = 0
    @Published var dailyGoal: TimeInterval = 120 * 60 // 2 hours by default
    @Published var scheduledBreaks: [Break] = []
    @Published var lastSyncTime: Date = Date()
    
    // Managed settings instance for enforcing restrictions
    private let store = ManagedSettingsStore()
    private var timer: Timer?
    private var authorizationCenter = AuthorizationCenter.shared
    private var ranchSystem = RanchSystem()
    private var statsSystem = StatsSystem()
    
    // Initialize with default values
    private init() {
        ErrorHandler.shared.log("ScreenTimeManager initializing", level: .info)
        loadSettings()
        setupTimer()
    }
    
    // Setup timer for periodic usage updates.
    // Real usage enforcement comes from DeviceActivity extension callbacks.
    // This timer is retained only for debug simulation and local stats display.
    private func setupTimer() {
        ErrorHandler.shared.log("Setting up usage timer", level: .debug)
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                #if DEBUG
                self?.updateUsageTime(simulateUsage: true)
                #endif
            }
        }
    }
    
    // Update current usage time
    private func updateUsageTime(simulateUsage: Bool = false) {
        if simulateUsage {
            currentUsageTime += 60 // DEBUG-only simulation path
        }
        ErrorHandler.shared.log("Updated usage time: \(currentUsageTime / 60) minutes", level: .debug)
        
        // Record today's stats
        statsSystem.recordToday(screenTime: currentUsageTime, points: ranchSystem.points)
        
        // Check if we need to send notifications
        checkBreakNotifications()
        
        // Save the updated state
        saveSettings()
    }
    
    // Request authorization for family controls
    func requestAuthorization() {
        ErrorHandler.shared.log("Requesting FamilyControls authorization", level: .info)
        Task {
            do {
                try await authorizationCenter.requestAuthorization(for: .individual)
                ErrorHandler.shared.log("Authorization granted", level: .info)
                self.isMonitoringActive = true
            } catch {
                ErrorHandler.shared.recordError(error, context: "FamilyControls Authorization")
            }
        }
    }
    
    // Start monitoring selected apps
    private func startMonitoring() {
        ErrorHandler.shared.log("Starting app monitoring", level: .info)
        
        if selectedApps.isEmpty {
            ErrorHandler.shared.log("No apps selected for monitoring", level: .warning)
            return
        }
        
        // Persist selection in app-group defaults so the DeviceActivity extension
        // can enforce shielding using the exact same selection payload.
        let userDefaults = UserDefaults(suiteName: AppGroup.identifier)
        if let encodedSelection = try? JSONEncoder().encode(selectedApps) {
            userDefaults?.set(encodedSelection, forKey: SharedDefaultsKey.selectedApps)
            userDefaults?.synchronize()
        }
        
        // Set up DeviceActivityCenter
        let center = DeviceActivityCenter()
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        
        let deviceActivityEvent = DeviceActivityEvent(
            applications: selectedApps.applicationTokens,
            threshold: DateComponents(minute: Int(dailyGoal / 60))
        )
        
        do {
            try center.startMonitoring(
                MonitoringConfig.activityName,
                during: schedule,
                events: [
                    .screenTime: deviceActivityEvent
                ]
            )
            ErrorHandler.shared.log("DeviceActivity monitoring started successfully", level: .info)
            
            // Listen for DeviceActivity events
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(handleDeviceActivityEvent),
                name: Notification.Name.deviceActivityThresholdReached,
                object: nil
            )
            
            NotificationCenter.default.post(name: Notification.Name.challengeCompleted, object: nil)
        } catch {
            ErrorHandler.shared.recordError(error, context: "Starting DeviceActivity Monitoring")
            ErrorHandler.shared.log("Failed to start monitoring: \(error.localizedDescription)", level: .error)
            isMonitoringActive = false
        }
    }
    
    // Handle device activity threshold reached
    @objc private func handleDeviceActivityEvent(notification: Notification) {
        ErrorHandler.shared.log("Device activity threshold reached", level: .info)
        
        // Schedule a notification with the cowboy animation
        Task { @MainActor in
            NotificationHandler.shared.scheduleScreenTimeWarning(timeUsed: Int(dailyGoal / 60))
            
            // Show the cowboy animation in the app if it's in the foreground
            showCowboyAnimation()
        }
    }
    
    // Show cowboy animation to alert user
    private func showCowboyAnimation() {
        ErrorHandler.shared.log("Showing cowboy animation for time limit alert", level: .info)
        
        // Post notification to show animation in ContentView
        NotificationCenter.default.post(name: Notification.Name.showCowboyAnimation, object: nil)
        
        // Add ranch points for reaching limit (gamification element)
        ranchSystem.addPoints(10, reason: "Reached screen time limit")
    }
    
    // Stop monitoring apps
    private func stopMonitoring() {
        ErrorHandler.shared.log("Stopping app monitoring", level: .info)
        
        // Remove notification observer
        NotificationCenter.default.removeObserver(self, name: Notification.Name.deviceActivityThresholdReached, object: nil)
        
        // Clear any restrictions
        store.shield.applications = Set()
        
        // Stop DeviceActivityCenter monitoring
        let center = DeviceActivityCenter()
        center.stopMonitoring([MonitoringConfig.activityName])
        
        ErrorHandler.shared.log("Monitoring stopped", level: .info)
    }
    
    // Check if we should send break notifications
    private func checkBreakNotifications() {
        ErrorHandler.shared.log("Checking if break notifications needed", level: .debug)
        
        // Check if we've exceeded the daily goal
        if currentUsageTime >= dailyGoal {
            ErrorHandler.shared.log("Daily usage goal exceeded, sending notification", level: .info)
            
            // Get name of the first selected app (if available)
            let appName = getFirstSelectedAppName() ?? "this app"
            
            // Use our enhanced notification with cowboy pixel art
            Task { @MainActor in
                NotificationHandler.shared.scheduleTimeUpNotification(for: appName)
            }
            
            // Add experience points to the ranch for taking a break
            ranchSystem.addPoints(50, reason: "Taking a screen time break")
        }
        
        // Check scheduled breaks
        for (index, breakTime) in scheduledBreaks.enumerated() {
            if let lastNotificationTime = breakTime.lastNotificationTime {
                // Skip if we've already notified within the cooldown period
                if Date().timeIntervalSince(lastNotificationTime) < 3600 { // 1 hour cooldown
                    continue
                }
            }
            
            // Trigger notification for this break time
            if breakTime.shouldTriggerNow() {
                ErrorHandler.shared.log("Break time reached for scheduled break: \(breakTime.name)", level: .info)
                
                // Schedule notification with a small random delay to prevent clustering
                let delay = Double.random(in: 0...5)
                Task { @MainActor in
                    NotificationHandler.shared.scheduleTimeUpNotification(for: breakTime.name, withDelay: delay)
                }
                
                // Update the last notification time
                scheduledBreaks[index].lastNotificationTime = Date()
                saveSettings()
                
                // Add experience points to the ranch for the scheduled break
                ranchSystem.addPoints(30, reason: "Scheduled break time")
            }
        }
    }
    
    // Helper to get the name of the first selected app
    private func getFirstSelectedAppName() -> String? {
        // This would normally use FamilyControls to get the actual app name
        // For now, we'll use a placeholder
        if let appId = UserDefaults.standard.string(forKey: "firstSelectedAppId") {
            return SampleApps.getAppName(forId: appId)
        }
        return nil
    }
    
    // Schedule a break period
    func scheduleBreak() {
        let break1 = Break(startTime: Date(), duration: 15 * 60) // 15 minute break
        scheduledBreaks.append(break1)
        ErrorHandler.shared.log("Break scheduled: \(break1.startTime)", level: .info)
        
        // Save settings
        saveSettings()
    }
    
    // Complete a break
    func completeBreak(id: UUID) {
        if let index = scheduledBreaks.firstIndex(where: { $0.id == id }) {
            scheduledBreaks[index].isCompleted = true
            ErrorHandler.shared.log("Break completed: \(id)", level: .info)
            
            // Reset usage time
            currentUsageTime = 0
            
            // Post notification about completed break
            NotificationCenter.default.post(name: Notification.Name.ranchRewardEarned, object: nil)
            
            // Add ranch planks reward
            let rewardAmount = 25
            ranchSystem.earnRanchPlanks(rewardAmount)
            
            // Schedule reward notification
            Task { @MainActor in
                NotificationHandler.shared.scheduleRanchRewardNotification(reward: rewardAmount)
            }
            
            // Save settings
            saveSettings()
        }
    }
    
    // Save settings to UserDefaults
    private func saveSettings() {
        let defaults = UserDefaults.standard
        defaults.set(isMonitoringActive, forKey: "isMonitoringActive")
        defaults.set(currentUsageTime, forKey: "currentUsageTime")
        defaults.set(dailyGoal, forKey: "dailyGoal")
        defaults.set(Date(), forKey: "lastSyncTime")
        
        // Save breaks
        if let breakData = try? JSONEncoder().encode(scheduledBreaks) {
            defaults.set(breakData, forKey: "scheduledBreaks")
        }
        
        ErrorHandler.shared.log("Settings saved", level: .debug)
    }
    
    // Load settings from UserDefaults
    private func loadSettings() {
        let defaults = UserDefaults.standard
        isMonitoringActive = defaults.bool(forKey: "isMonitoringActive")
        currentUsageTime = defaults.double(forKey: "currentUsageTime")
        dailyGoal = defaults.double(forKey: "dailyGoal")
        
        if let syncTime = defaults.object(forKey: "lastSyncTime") as? Date {
            lastSyncTime = syncTime
        }
        
        // Load breaks
        if let breakData = defaults.data(forKey: "scheduledBreaks"),
           let decodedBreaks = try? JSONDecoder().decode([Break].self, from: breakData) {
            scheduledBreaks = decodedBreaks
        }
        
        ErrorHandler.shared.log("Settings loaded", level: .debug)
        ErrorHandler.shared.log("Current usage time: \(currentUsageTime / 60) minutes", level: .debug)
    }
    
    // Reset all settings
    func resetSettings() {
        ErrorHandler.shared.log("Resetting all screen time settings", level: .info)
        
        UserDefaults.standard.removeObject(forKey: "isMonitoringActive")
        UserDefaults.standard.removeObject(forKey: "dailyGoal")
        UserDefaults.standard.removeObject(forKey: "currentUsageTime")
        
        isMonitoringActive = false
        dailyGoal = 120 * 60 // 2 hours
        currentUsageTime = 0
        selectedApps = ActivitySelection()
        scheduledBreaks = []
        
        // Clear managed settings
        store.shield.applications = Set()
        
        // Save reset state
        saveSettings()
        
        ErrorHandler.shared.log("All settings reset", level: .info)
    }
}

// Model for representing a scheduled break from screen time
struct Break: Identifiable, Codable {
    var id = UUID()
    var startTime: Date
    var duration: TimeInterval // in seconds
    var isCompleted: Bool = false
    var lastNotificationTime: Date?
    
    var endTime: Date {
        return startTime.addingTimeInterval(duration)
    }
    
    var name: String {
        // This would normally use FamilyControls to get the actual app name
        // For now, we'll use a placeholder
        if let appId = UserDefaults.standard.string(forKey: "firstSelectedAppId") {
            return SampleApps.getAppName(forId: appId)
        }
        return "Unknown App"
    }
    
    var shouldTriggerNow: () -> Bool {
        { Date() >= endTime }
    }
}

// Custom device activity name for scheduling
extension DeviceActivityName {
    static let daily = Self("daily")
}

// Custom authorization status enum to replace FamilyControls.AuthorizationStatus
enum AuthorizationStatus {
    case notDetermined
    case denied
    case approved
}

// Extension for AuthorizationStatus
extension AuthorizationStatus {
    var description: String {
        switch self {
        case .notDetermined:
            return "Not Determined"
        case .approved:
            return "Approved"
        case .denied:
            return "Denied"
        }
    }
}

// Extension for device activity event names
extension DeviceActivityEvent.Name {
    static let screenTime = Self("screenTime")
}