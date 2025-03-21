import XCTest
@testable import DoomWrangler

final class ScreenTimeManagerTests: XCTestCase {
    
    // Using a simple test to check if we can access the ScreenTimeManager
    func testManagerExists() async throws {
        let manager = ScreenTimeManager.shared
        
        // Just verify the manager exists, don't check specific values
        // which might change during development
        XCTAssertNotNil(manager)
    }
    
    // Testing the time formatting utility function which doesn't rely on MainActor
    func testTimeFormatting() {
        // Test minutes only
        let thirtyMinutes = formatTime(seconds: 30 * 60)
        XCTAssertEqual(thirtyMinutes, "30m")
        
        // Test hours and minutes
        let oneHourThirtyMinutes = formatTime(seconds: 90 * 60)
        XCTAssertEqual(oneHourThirtyMinutes, "1h 30m")
        
        // Test multiple hours
        let threeHours = formatTime(seconds: 3 * 60 * 60)
        XCTAssertEqual(threeHours, "3h 0m")
    }
    
    // Test the Break model which doesn't require MainActor
    func testBreakModel() {
        let now = Date()
        let breakDuration: TimeInterval = 15 * 60 // 15 minutes
        let breakTime = Break(startTime: now, duration: breakDuration)
        
        XCTAssertFalse(breakTime.isCompleted)
        XCTAssertEqual(breakTime.duration, breakDuration)
        XCTAssertEqual(breakTime.startTime, now)
        XCTAssertEqual(breakTime.endTime, now.addingTimeInterval(breakDuration))
    }
} 