import Foundation

// Centralized location for all notification names used throughout the app
extension Notification.Name {
    // Notification for when Screen Time authorization status changes
    static let authorizationStatusDidChange = Notification.Name("authorizationStatusDidChange")
    
    // Notification for when Screen Time activity selection changes
    static let activitySelectionDidChange = Notification.Name("activitySelectionDidChange")
    
    // Notification for dismissing cowboy animation
    static let dismissCowboyAnimation = Notification.Name("dismissCowboyAnimation")
    
    // Notification for showing cowboy animation
    static let showCowboyAnimation = Notification.Name("showCowboyAnimation")
    
    // Notification for when an app limit is reached
    static let appLimitReached = Notification.Name("appLimitReached")
    
    // Notification for ranch points earned
    static let ranchPointsEarned = Notification.Name("ranchPointsEarned")
    
    // Screen time notifications
    static let ranchRewardEarned = Notification.Name("ranchRewardEarned")
    static let challengeCompleted = Notification.Name("challengeCompleted")
    static let deviceActivityThresholdReached = Notification.Name("deviceActivityThresholdReached")
    
    // Game notifications
    static let showLassoGame = Notification.Name("showLassoGame")
    static let earnRanchReward = Notification.Name("earnRanchReward")
} 