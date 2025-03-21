import XCTest
@testable import DoomWrangler

final class DoomWranglerTests: XCTestCase {
    
    func testModelsInitialization() {
        // Test ActivitySelection initialization
        let emptySelection = ActivitySelection()
        XCTAssertTrue(emptySelection.isEmpty)
        XCTAssertEqual(emptySelection.count, 0)
        
        // Test Break model
        let breakTime = Break(startTime: Date(), duration: 15 * 60)
        XCTAssertFalse(breakTime.isCompleted)
        XCTAssertEqual(breakTime.duration, 15 * 60)
        XCTAssertTrue(breakTime.endTime > breakTime.startTime)
    }
    
    func testNotificationHelperRandomMessages() {
        // Test random message generation
        let screenTimeWarningMessage = NotificationHelper.randomMessage(from: NotificationHelper.screenTimeWarningCategory)
        XCTAssertFalse(screenTimeWarningMessage.isEmpty)
        
        let screenTimeBreakMessage = NotificationHelper.randomMessage(from: NotificationHelper.screenTimeBreakCategory)
        XCTAssertFalse(screenTimeBreakMessage.isEmpty)
        
        let ranchRewardMessage = NotificationHelper.randomMessage(from: NotificationHelper.ranchRewardCategory)
        XCTAssertFalse(ranchRewardMessage.isEmpty)
        
        let defaultMessage = NotificationHelper.randomMessage(from: "unknown")
        XCTAssertEqual(defaultMessage, "Howdy, partner!")
    }
    
    func testNotificationNameConstants() {
        // Test notification name constants
        XCTAssertEqual(Notification.Name.challengeCompleted.rawValue, "challengeCompleted")
        XCTAssertEqual(Notification.Name.ranchRewardEarned.rawValue, "ranchRewardEarned")
        XCTAssertEqual(Notification.Name.dismissCowboyAnimation.rawValue, "dismissCowboyAnimation")
    }
    
    func testTimeFormatting() {
        // Test the formatTime function
        let thirtyMinutes = formatTime(seconds: 30 * 60)
        XCTAssertEqual(thirtyMinutes, "30m")
        
        let oneHourThirtyMinutes = formatTime(seconds: 90 * 60)
        XCTAssertEqual(oneHourThirtyMinutes, "1h 30m")
    }
} 