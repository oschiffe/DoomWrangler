//
//  DoomWranglerMonitor.swift
//  DoomWranglerMonitor
//
//  Created for DoomWrangler App
//

import DeviceActivity
import ManagedSettings
import UserNotifications
import SwiftUI

// Main monitor class for the DeviceActivity extension
class DoomWranglerMonitor: DeviceActivityMonitor {
    // Called when an event reaches its threshold
    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        
        NSLog("DoomWranglerMonitor: eventDidReachThreshold called for activity: \(activity.rawValue), event: \(event.rawValue)")
        
        // Check if this is our screen time event
        if event.rawValue == "screenTime" {
            NSLog("DoomWranglerMonitor: Screen time limit reached")
            
            // Use Task to handle async operations
            Task {
                // Get the selected app tokens
                if let selectedAppTokenData = UserDefaults.standard.data(forKey: "selectedAppTokenIds"),
                   let selectedAppTokenIds = try? JSONDecoder().decode([String].self, from: selectedAppTokenData) {
                    
                    NSLog("DoomWranglerMonitor: Found \(selectedAppTokenIds.count) app tokens to restrict")
                    
                    // Apply restrictions
                    await applyAppRestrictions()
                } else {
                    NSLog("DoomWranglerMonitor: No app tokens found in UserDefaults")
                }
                
                // Schedule notifications
                await scheduleNotifications()
            }
        }
        
        // User reached the activity threshold
        NSLog("Device activity event reached threshold: \(event.rawValue)")
        
        // Configure the restriction
        _ = ManagedSettingsStore()
    }
    
    // Apply app restrictions using ManagedSettingsStore
    @MainActor
    private func applyAppRestrictions() {
        _ = ManagedSettingsStore()
        NSLog("DoomWranglerMonitor: Restrictions would be applied in a real app")
    }
    
    // Called when a Device Activity monitoring interval starts
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        
        NSLog("DoomWranglerMonitor: intervalDidStart called for activity: \(activity.rawValue)")
        
        // Start fresh - remove any existing restrictions on the main thread
        Task { @MainActor in
            let store = ManagedSettingsStore()
            store.shield.applications = []
        }
    }
    
    // Called when a Device Activity monitoring interval ends
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        
        NSLog("DoomWranglerMonitor: intervalDidEnd called for activity: \(activity.rawValue)")
        
        // Remove restrictions at the end of the monitoring interval on the main thread
        Task { @MainActor in
            let store = ManagedSettingsStore()
            store.shield.applications = []
        }
    }
    
    // Called when an event is about to reach its threshold (warning)
    override func eventWillReachThresholdWarning(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventWillReachThresholdWarning(event, activity: activity)
        
        NSLog("DoomWranglerMonitor: eventWillReachThresholdWarning for activity: \(activity.rawValue), event: \(event.rawValue)")
    }
    
    // Schedule notifications when time limit is reached
    private func scheduleNotifications() async {
        NSLog("DoomWranglerMonitor: Scheduling notifications")
        
        // Create notification content on the main thread
        let content = await createNotificationContent()
        
        // Register the category on main thread
        await registerNotificationCategories()
        
        // Create a trigger and request
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "screenTimeLimitReached-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        // Add the request to the notification center
        do {
            try await UNUserNotificationCenter.current().add(request)
            NSLog("DoomWranglerMonitor: Notification scheduled successfully")
            
            // Also post a local notification to launch the main app which can show the full animation
            await postLocalNotification()
        } catch {
            NSLog("DoomWranglerMonitor: Error sending notification: \(error.localizedDescription)")
        }
    }
    
    // Create notification content on the main thread
    @MainActor
    private func createNotificationContent() -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = "Whoa Partner! 🤠"
        content.body = "You've reached your daily limit. Take a break to earn ranch rewards!"
        content.sound = .default
        content.categoryIdentifier = "screenTimeLimit"
        return content
    }
    
    // Register notification categories on the main thread
    @MainActor
    private func registerNotificationCategories() {
        // Add a custom action to open the app
        let openAppAction = UNNotificationAction(
            identifier: "openApp",
            title: "Open DoomWrangler",
            options: .foreground
        )
        
        // Create a category for the notification
        let category = UNNotificationCategory(
            identifier: "screenTimeLimit",
            actions: [openAppAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Register the category
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
    
    // Post a notification that the main app can listen for
    private func postLocalNotification() async {
        NSLog("DoomWranglerMonitor: Posting local notification for main app")
        
        await updateSharedUserDefaults()
        
        // Create notification on the main thread
        let content = await createCowboyNotificationContent()
        
        // Create a trigger and request (1 second delay)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "cowboy-animation-alert-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        // Add the notification request
        do {
            try await UNUserNotificationCenter.current().add(request)
            NSLog("DoomWranglerMonitor: Enhanced notification with cowboy theme scheduled successfully")
        } catch {
            NSLog("DoomWranglerMonitor: Error sending enhanced notification: \(error.localizedDescription)")
        }
    }
    
    // Update shared UserDefaults on the main thread
    @MainActor
    private func updateSharedUserDefaults() {
        // Save data to shared UserDefaults
        let userDefaults = UserDefaults(suiteName: "group.com.doomteem.DoomWrangler")
        userDefaults?.set(true, forKey: "shouldShowCowboyAnimation")
        userDefaults?.set(Date().timeIntervalSince1970, forKey: "lastLimitReachedTime")
        userDefaults?.set("deviceActivityThresholdReached", forKey: "pendingNotificationType")
        userDefaults?.synchronize()
        
        NSLog("DoomWranglerMonitor: Data saved to shared UserDefaults")
    }
    
    // Create a cowboy-themed notification content on the main thread
    @MainActor
    private func createCowboyNotificationContent() -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = "🤠 YEEHAW! Time Limit Reached! 🤠"
        content.body = "The Doom Wrangler has lassoed your scrolling! Open the app to see your cowboy friend."
        content.sound = UNNotificationSound.default
        content.categoryIdentifier = "cowboyAlert"
        return content
    }
} 