//
//  AppDelegate.swift
//  DoomWrangler
//
//  Created for DoomWrangle App
//

import UIKit
import UserNotifications
import os.log

class AppDelegate: UIResponder, UIApplicationDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Initialize ErrorHandler early to set up logging
        ErrorHandler.shared.log("Application did finish launching", level: .info)
        
        // Use NotificationHandler for notification handling
        _ = NotificationHandler.shared
        
        // Set up exception handler to catch crashes
        setupExceptionHandler()
        
        // Log app version and build information
        if let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
           let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            ErrorHandler.shared.log("App Version: \(appVersion), Build: \(buildNumber)", level: .info)
        }
        
        return true
    }
    
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        ErrorHandler.shared.log("Configuring scene session", level: .debug)
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        ErrorHandler.shared.log("Scene sessions discarded: \(sceneSessions.count)", level: .debug)
    }
    
    // MARK: - App Lifecycle
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        ErrorHandler.shared.log("Application will enter foreground", level: .debug)
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        ErrorHandler.shared.log("Application did become active", level: .info)
        
        // Check if we should show the cowboy animation
        checkForCowboyAnimation()
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        ErrorHandler.shared.log("Application will resign active", level: .debug)
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        ErrorHandler.shared.log("Application did enter background", level: .debug)
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        ErrorHandler.shared.log("Application will terminate", level: .info)
        // Save any unsaved data
    }
    
    // MARK: - Error Handling
    
    private func setupExceptionHandler() {
        NSSetUncaughtExceptionHandler { exception in
            ErrorHandler.shared.log("Uncaught exception: \(exception.name.rawValue), reason: \(exception.reason ?? "unknown")", level: .critical)
            ErrorHandler.shared.log("Stack trace: \(exception.callStackSymbols.joined(separator: "\n"))", level: .critical)
        }
    }
    
    func handleError(_ error: Error, context: String) {
        ErrorHandler.shared.recordError(error, context: context)
    }
    
    // MARK: - Deep Linking
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        // Handle deep links here
        ErrorHandler.shared.log("App opened with URL: \(url.absoluteString)", level: .info)
        return true
    }
    
    // MARK: - Background Tasks
    
    func registerBackgroundTasks() {
        // Register background tasks if needed
        ErrorHandler.shared.log("Registering background tasks", level: .debug)
    }
    
    // Check if we should show the cowboy animation (triggered by extension)
    func checkForCowboyAnimation() {
        let userDefaults = UserDefaults(suiteName: "group.com.doomteem.DoomWrangler")
        
        if let shouldShow = userDefaults?.bool(forKey: "shouldShowCowboyAnimation"), shouldShow {
            ErrorHandler.shared.log("Showing cowboy animation triggered by extension", level: .info)
            
            // Get the time when the limit was reached
            let lastLimitTime = userDefaults?.double(forKey: "lastLimitReachedTime") ?? 0
            let lastLimitDate = Date(timeIntervalSince1970: lastLimitTime)
            
            // Only show if it's recent (within the last minute)
            if Date().timeIntervalSince(lastLimitDate) < 60 {
                // Post notification to show the animation
                NotificationCenter.default.post(name: Notification.Name.showCowboyAnimation, object: nil)
                
                // Reset the flag
                userDefaults?.set(false, forKey: "shouldShowCowboyAnimation")
                userDefaults?.synchronize()
            } else {
                // Reset old flags
                userDefaults?.set(false, forKey: "shouldShowCowboyAnimation")
                userDefaults?.synchronize()
            }
        }
    }
}