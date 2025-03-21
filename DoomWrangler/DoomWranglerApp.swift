//
//  DoomWranglerApp.swift
//  DoomWrangler
//
//  Created by Owen Schifferli on 3/16/25.
//

import SwiftUI
import UserNotifications
import FamilyControls
import os.log

@main
struct DoomWranglerApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    private let logger = Logger(subsystem: "com.app.DoomWrangler", category: "Application")
    
    init() {
        // Initialize logging subsystem
        logger.info("DoomWrangler initializing")
        
        // Log device information
        let device = UIDevice.current
        logger.info("Device: \(device.name), iOS \(device.systemVersion), Model: \(device.model)")
        
        // Force ErrorHandler initialization to ensure logging is ready
        _ = ErrorHandler.shared
        
        // Print a log that will appear in console
        print("🤠 DoomWrangler starting up")
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(ScreenTimeManager.shared)
                .environmentObject(RanchSystem())
                .environmentObject(StatsSystem())
                .onAppear {
                    // Set up initial state
                    logger.info("Main ContentView appeared")
                    print("DoomWrangler main view loaded")
                    
                    // Log any debugging info
                    #if DEBUG
                    logger.debug("App running in DEBUG mode")
                    #endif
                }
        }
    }
}