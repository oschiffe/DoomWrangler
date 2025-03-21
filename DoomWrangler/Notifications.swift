import Foundation
import UserNotifications

// Notification categories and types
struct NotificationHelper {
    // Notification categories
    static let screenTimeWarningCategory = "screenTimeWarning"
    static let screenTimeBreakCategory = "screenTimeBreak" 
    static let ranchRewardCategory = "ranchReward"
    
    // Notification messages by category
    static let screenTimeWarningMessages = [
        "Yeehaw, stop scrollin' partner!",
        "Rangle your scroll, cowpoke!",
        "Spiraling? Lasso it in, partner!",
        "Whoa there, bronco! Your screen time's galloping away!",
        "Time to corral that doom scrollin', sheriff!",
        "You've been on the digital trail for too long!",
        "Your eyes need a rest from the prairie of pixels!"
    ]
    
    static let screenTimeBreakMessages = [
        "Time to mosey on back to the real world!",
        "The digital saloon is closin' for now, partner!",
        "Hitch your horse and take a break from the screen!",
        "Even the fastest gunslinger needs rest from the digital frontier!",
        "Your ranch needs tendin' to - time to log off!",
        "The sunset's mighty fine outside - maybe take a gander?"
    ]
    
    static let ranchRewardMessages = [
        "You've earned yourself a new ranch upgrade, partner!",
        "Your digital homestead is growin' - keep it up!",
        "New critter joined your ranch! Good job wranglin' that screen time!",
        "Your discipline earned you a new item for your ranch!",
        "The ranch is flourishin' thanks to your healthy habits!"
    ]
    
    // Helper to get a random message from a category
    static func randomMessage(from category: String) -> String {
        switch category {
        case screenTimeWarningCategory:
            return screenTimeWarningMessages.randomElement() ?? screenTimeWarningMessages[0]
        case screenTimeBreakCategory:
            return screenTimeBreakMessages.randomElement() ?? screenTimeBreakMessages[0]
        case ranchRewardCategory:
            return ranchRewardMessages.randomElement() ?? ranchRewardMessages[0]
        default:
            return "Howdy, partner!"
        }
    }
}

// Note: Notification.Name extensions are centralized in NotificationNames.swift 