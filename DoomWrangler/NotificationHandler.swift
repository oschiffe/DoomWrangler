import Foundation
import UserNotifications
import SwiftUI
import MobileCoreServices
import UniformTypeIdentifiers
import UIKit

/// Handles all app notifications
@MainActor
class NotificationHandler {
    static let shared = NotificationHandler()
    
    private init() {
        ErrorHandler.shared.log("NotificationHandler initialized", level: .info)
        requestNotificationPermissions()
    }
    
    /// Request permissions for sending notifications
    func requestNotificationPermissions() {
        ErrorHandler.shared.log("Requesting notification permissions", level: .info)
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            if success {
                ErrorHandler.shared.log("Notification permissions granted", level: .info)
            } else {
                // Handle the error or inform the user
                ErrorHandler.shared.recordError(error ?? NSError(domain: "Notification", code: 1, userInfo: [NSLocalizedDescriptionKey: "Permission denied"]), context: "Notification Permissions")
            }
        }
    }
    
    // Schedule a notification for screen time warning
    func scheduleScreenTimeWarning(timeUsed: Int) {
        ErrorHandler.shared.log("Scheduling screen time warning for \(timeUsed) minutes", level: .info)
        
        // Create the notification content
        let content = UNMutableNotificationContent()
        content.title = "Whoa there, partner!"
        content.body = "You've been on your apps for \(timeUsed) minutes. Time to take a break!"
        content.sound = .default
        content.categoryIdentifier = "SCREEN_TIME_WARNING"
        
        // Add pixel art attachment to the notification
        if let cowboyAttachment = createCowboyAttachment() {
            content.attachments = [cowboyAttachment]
            ErrorHandler.shared.log("Added cowboy pixel art to notification", level: .debug)
        }
        
        // Configure the notification actions
        let breakAction = UNNotificationAction(
            identifier: "TAKE_BREAK_ACTION",
            title: "Take a Break",
            options: .foreground
        )
        
        let category = UNNotificationCategory(
            identifier: "SCREEN_TIME_WARNING",
            actions: [breakAction],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
        
        // Create the trigger (immediate in this case)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        // Create the request
        let request = UNNotificationRequest(
            identifier: "screen-time-warning-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        // Schedule the notification
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                ErrorHandler.shared.recordError(error, context: "Schedule Screen Time Warning")
            } else {
                ErrorHandler.shared.log("Screen time warning scheduled successfully", level: .debug)
            }
        }
    }
    
    /// Schedule a notification for a completed challenge
    func scheduleChallengeCompleted(points: Int) {
        ErrorHandler.shared.log("Scheduling challenge completed notification for \(points) points", level: .info)
        
        let content = UNMutableNotificationContent()
        content.title = "Yeehaw! Challenge Completed!"
        content.body = "You've earned \(points) ranch points! Come back to see your ranch grow!"
        content.sound = .default
        
        // Create the trigger (immediate in this case)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        // Create the request
        let request = UNNotificationRequest(
            identifier: "challenge-completed-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        // Schedule the notification
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                ErrorHandler.shared.recordError(error, context: "Schedule Challenge Completed")
            } else {
                ErrorHandler.shared.log("Challenge completed notification scheduled successfully", level: .debug)
            }
        }
    }
    
    /// Schedule a notification for a break reminder
    func scheduleBreakReminder(when: Date) {
        ErrorHandler.shared.log("Scheduling break reminder for \(when)", level: .info)
        
        let content = UNMutableNotificationContent()
        content.title = "Break Time!"
        content.body = "Time to step away from your device and enjoy the real world, partner!"
        content.sound = .default
        
        // Create a date components trigger
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: when)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        // Create the request
        let request = UNNotificationRequest(
            identifier: "break-reminder-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        // Schedule the notification
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                ErrorHandler.shared.recordError(error, context: "Schedule Break Reminder")
            } else {
                ErrorHandler.shared.log("Break reminder scheduled successfully for \(when)", level: .debug)
            }
        }
    }
    
    /// Schedule a notification for a daily usage summary
    func scheduleDailyUsageSummary(totalMinutes: Int, breaksTaken: Int) {
        ErrorHandler.shared.log("Scheduling daily usage summary for \(totalMinutes) minutes, \(breaksTaken) breaks", level: .info)
        
        let content = UNMutableNotificationContent()
        content.title = "Daily Wrangling Report"
        content.body = "Today you used your apps for \(totalMinutes) minutes and took \(breaksTaken) breaks. Keep it up, partner!"
        content.sound = .default
        
        // Create the trigger for 9 PM
        var dateComponents = DateComponents()
        dateComponents.hour = 21
        dateComponents.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        
        // Create the request
        let request = UNNotificationRequest(
            identifier: "daily-summary-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        // Schedule the notification
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                ErrorHandler.shared.recordError(error, context: "Schedule Daily Usage Summary")
            } else {
                ErrorHandler.shared.log("Daily usage summary scheduled successfully", level: .debug)
            }
        }
    }
    
    /// Schedule a notification for ranch rewards
    func scheduleRanchRewardNotification(reward: Int) {
        ErrorHandler.shared.log("Scheduling ranch reward notification for \(reward) planks", level: .info)
        
        let content = UNMutableNotificationContent()
        content.title = "Yeehaw, Partner!"
        content.body = "You've earned \(reward) ranch planks for your hard work!"
        content.sound = UNNotificationSound.default
        
        // Add a category for ranch rewards
        content.categoryIdentifier = "RANCH_REWARD"
        
        // Configure actions
        let viewRanchAction = UNNotificationAction(
            identifier: "VIEW_RANCH_ACTION",
            title: "View Ranch",
            options: .foreground
        )
        
        let category = UNNotificationCategory(
            identifier: "RANCH_REWARD",
            actions: [viewRanchAction],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
        
        // Show immediately
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        // Create the request
        let request = UNNotificationRequest(identifier: "ranch-reward-\(UUID().uuidString)", content: content, trigger: trigger)
        
        // Add the request to the notification center
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                ErrorHandler.shared.recordError(error, context: "Ranch Reward Notification")
            } else {
                ErrorHandler.shared.log("Ranch reward notification scheduled successfully", level: .info)
            }
        }
    }
    
    /// Remove all pending notifications
    func removeAllPendingNotifications() {
        ErrorHandler.shared.log("Removing all pending notifications", level: .info)
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    /// Remove specific notification by identifier
    func removeNotification(withIdentifier identifier: String) {
        ErrorHandler.shared.log("Removing notification with identifier: \(identifier)", level: .debug)
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    // Function to create a custom notification with pixel art
    func scheduleTimeUpNotification(for appName: String, withDelay delay: TimeInterval = 0) {
        ErrorHandler.shared.log("Scheduling time up notification for app: \(appName)", level: .info)
        
        let content = UNMutableNotificationContent()
        content.title = "Whoa Partner!"
        content.body = "You've hit your limit for \(appName)! Time to take a break."
        content.sound = UNNotificationSound.default
        
        // Add cowboy image attachments
        if let imageData = renderCowboyImageForNotification() {
            do {
                // Create a temporary URL for the image
                let temporaryDirectory = FileManager.default.temporaryDirectory
                let imageURL = temporaryDirectory.appendingPathComponent("\(UUID().uuidString).png")
                
                try imageData.write(to: imageURL)
                
                // Add the attachment
                let attachment = try UNNotificationAttachment(
                    identifier: "cowboyImage",
                    url: imageURL,
                    options: [UNNotificationAttachmentOptionsTypeHintKey: "public.png"]
                )
                content.attachments = [attachment]
                
                ErrorHandler.shared.log("Successfully created notification attachment", level: .debug)
            } catch {
                ErrorHandler.shared.recordError(error, context: "Creating notification attachment")
            }
        }
        
        // Create the trigger with optional delay
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1.0 + delay, repeats: false)
        
        // Create the request
        let request = UNNotificationRequest(identifier: "timeUp-\(UUID().uuidString)", content: content, trigger: trigger)
        
        // Add the request to notification center
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                ErrorHandler.shared.recordError(error, context: "Adding notification request")
            } else {
                ErrorHandler.shared.log("Successfully scheduled notification for \(appName)", level: .debug)
            }
        }
    }
    
    // Render cowboy pixel art as an image for notifications
    private func renderCowboyImageForNotification() -> Data? {
        ErrorHandler.shared.log("Rendering cowboy image for notification", level: .debug)
        
        // Create a simple UIKit view with a gradient
        let size = CGSize(width: 300, height: 300)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        let uiImage = renderer.image { context in
            // Draw gradient background
            let colors = [
                UIColor(red: 0.82, green: 0.71, blue: 0.55, alpha: 1.0).cgColor, // Tan
                UIColor(red: 0.72, green: 0.53, blue: 0.34, alpha: 1.0).cgColor  // Darker tan
            ]
            let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors as CFArray,
                locations: [0.0, 1.0]
            )!
            
            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint.zero,
                end: CGPoint(x: 0, y: size.height),
                options: []
            )
            
            // Draw western-style border
            UIColor.brown.setStroke()
            context.cgContext.setLineWidth(5)
            context.cgContext.setLineDash(phase: 0, lengths: [8, 4])
            let borderRect = CGRect(x: 8, y: 8, width: size.width - 16, height: size.height - 16)
            context.cgContext.addRect(borderRect)
            context.cgContext.strokePath()
            
            // Add title text
            let titleText = "DOOM WRANGLER" as NSString
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 18, weight: .bold),
                .foregroundColor: UIColor(red: 0.23, green: 0.14, blue: 0.07, alpha: 1.0),
                .strokeColor: UIColor.black,
                .strokeWidth: -1.0
            ]
            let titleSize = titleText.size(withAttributes: titleAttributes)
            let titleRect = CGRect(
                x: (size.width - titleSize.width) / 2,
                y: 15,
                width: titleSize.width,
                height: titleSize.height
            )
            titleText.draw(in: titleRect, withAttributes: titleAttributes)
            
            // Add caption at bottom
            let captionText = "Time's up, partner!" as NSString
            let captionAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14, weight: .medium),
                .foregroundColor: UIColor(red: 0.23, green: 0.14, blue: 0.07, alpha: 1.0)
            ]
            let captionSize = captionText.size(withAttributes: captionAttributes)
            let captionRect = CGRect(
                x: (size.width - captionSize.width) / 2,
                y: size.height - captionSize.height - 15,
                width: captionSize.width,
                height: captionSize.height
            )
            captionText.draw(in: captionRect, withAttributes: captionAttributes)
        }
        
        // Convert to PNG data
        return uiImage.pngData()
    }
    
    // Create a notification attachment with cowboy pixel art
    private func createCowboyAttachment() -> UNNotificationAttachment? {
        ErrorHandler.shared.log("Creating cowboy attachment for notification", level: .debug)
        
        do {
            // Create a temporary URL to save the image
            let fileURL = try FileManager.default.url(
                for: .cachesDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            ).appendingPathComponent("cowboy_notification_\(UUID().uuidString).png")
            
            // Generate the image from our pixel art
            if let cowboyImage = renderCowboyImage() {
                // Save the image data to the URL
                if let imageData = cowboyImage.pngData() {
                    try imageData.write(to: fileURL)
                    
                    // Create attachment from the file URL
                    let attachment = try UNNotificationAttachment(
                        identifier: "cowboyImage",
                        url: fileURL,
                        options: [UNNotificationAttachmentOptionsTypeHintKey: "public.png"]
                    )
                    
                    ErrorHandler.shared.log("Successfully created cowboy attachment", level: .debug)
                    return attachment
                } else {
                    ErrorHandler.shared.log("Failed to convert cowboy image to PNG data", level: .error)
                }
            } else {
                ErrorHandler.shared.log("Failed to render cowboy image", level: .error)
            }
            return nil
        } catch {
            ErrorHandler.shared.recordError(error, context: "Create Cowboy Attachment")
            return nil
        }
    }
    
    // Render the cowboy image for notifications
    private func renderCowboyImage() -> UIImage? {
        ErrorHandler.shared.log("Rendering cowboy image", level: .debug)
        
        // Create a simplified pixel grid directly
        let pixelGrid = [[Int]]([
            [0, 0, 1, 1, 1, 1, 0, 0],
            [0, 1, 1, 1, 1, 1, 1, 1],
            [0, 1, 2, 2, 2, 2, 1, 0],
            [0, 0, 2, 3, 3, 2, 0, 0],
            [0, 0, 2, 2, 2, 2, 0, 0],
            [0, 0, 2, 2, 2, 2, 0, 0],
            [0, 0, 4, 0, 0, 4, 0, 0],
            [0, 0, 5, 0, 0, 5, 0, 0]
        ])
        
        let colorPalette = [
            UIColor.clear,              // 0: Transparent
            UIColor.brown,              // 1: Brown (hat)
            UIColor(red: 1.0, green: 0.8, blue: 0.6, alpha: 1.0), // 2: Light tan (face)
            UIColor.black,              // 3: Black (eyes)
            UIColor.blue,               // 4: Blue (jeans)
            UIColor.black               // 5: Black (boots)
        ]
        
        let size: CGFloat = 200 // Larger size for better visibility
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        
        return renderer.image { context in
            // Create gradient background
            let colors = [
                UIColor(red: 0.82, green: 0.71, blue: 0.55, alpha: 1.0).cgColor, // Tan
                UIColor(red: 0.72, green: 0.53, blue: 0.34, alpha: 1.0).cgColor  // Darker tan
            ]
            let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors as CFArray,
                locations: [0.0, 1.0]
            )!
            
            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint.zero,
                end: CGPoint(x: 0, y: size),
                options: []
            )
            
            // Add a western-style border with worn edges
            UIColor.brown.setStroke()
            context.cgContext.setLineWidth(5)
            context.cgContext.setLineDash(phase: 0, lengths: [8, 4])
            let borderRect = CGRect(x: 8, y: 8, width: size - 16, height: size - 16)
            context.cgContext.addRect(borderRect)
            context.cgContext.strokePath()
            
            // Calculate pixel size for 8x8 grid 
            let pixelSize: CGFloat = size / 9 // Slightly smaller for better border
            let startX: CGFloat = (size - (8 * pixelSize)) / 2
            let startY: CGFloat = (size - (8 * pixelSize)) / 2 + 10 // Move down for title
            
            // Draw each pixel
            for y in 0..<8 {
                for x in 0..<8 {
                    let pixelValue = pixelGrid[y][x]
                    
                    // Skip transparent pixels
                    if pixelValue == 0 {
                        continue
                    }
                    
                    // Get color from the color palette or use a default
                    let color = pixelValue < colorPalette.count ? 
                        colorPalette[pixelValue] : .gray
                    
                    // Convert to UIColor and draw the pixel
                    color.setFill()
                    let pixelRect = CGRect(
                        x: startX + CGFloat(x) * pixelSize,
                        y: startY + CGFloat(y) * pixelSize,
                        width: pixelSize,
                        height: pixelSize
                    )
                    
                    // Draw with slightly rounded corners for a softer look
                    let path = UIBezierPath(roundedRect: pixelRect, cornerRadius: 1)
                    path.fill()
                }
            }
            
            // Add title text with western style
            let titleText = "DOOM WRANGLER" as NSString
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 18, weight: .bold),
                .foregroundColor: UIColor(red: 0.23, green: 0.14, blue: 0.07, alpha: 1.0), // Dark brown
                .strokeColor: UIColor.black,
                .strokeWidth: -1.0 // Negative for filled text with outline
            ]
            let titleSize = titleText.size(withAttributes: titleAttributes)
            let titleRect = CGRect(
                x: (size - titleSize.width) / 2,
                y: 15,
                width: titleSize.width,
                height: titleSize.height
            )
            titleText.draw(in: titleRect, withAttributes: titleAttributes)
            
            // Add caption at bottom
            let captionText = "Time's up, partner!" as NSString
            let captionAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14, weight: .medium),
                .foregroundColor: UIColor(red: 0.23, green: 0.14, blue: 0.07, alpha: 1.0) // Dark brown
            ]
            let captionSize = captionText.size(withAttributes: captionAttributes)
            let captionRect = CGRect(
                x: (size - captionSize.width) / 2,
                y: size - captionSize.height - 15,
                width: captionSize.width,
                height: captionSize.height
            )
            captionText.draw(in: captionRect, withAttributes: captionAttributes)
        }
    }
}

// MARK: - Notification Categories
extension NotificationHandler {
    // ... existing code ...
} 