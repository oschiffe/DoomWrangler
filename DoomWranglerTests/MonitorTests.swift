import XCTest
import DeviceActivity
import ManagedSettings
@testable import DoomWrangler
@testable import DoomWranglerMonitor

final class MonitorTests: XCTestCase {
    
    // Test that the monitor class exists and can be instantiated
    func testMonitorExists() {
        let monitor = DoomWranglerMonitor()
        XCTAssertNotNil(monitor)
    }
    
    // Test that the monitor can handle interval end events
    func testIntervalDidEnd() {
        let monitor = DoomWranglerMonitor()
        
        // This is a simple test to ensure the method doesn't crash
        // We can't fully test the behavior since it depends on ManagedSettingsStore
        // which requires actual device permissions
        monitor.intervalDidEnd(for: DeviceActivityName("testActivity"))
        
        // If we reach here without crashing, the test passes
        XCTAssertTrue(true)
    }
    
    // Test that the monitor can handle events
    func testEventDidReachThreshold() {
        let monitor = DoomWranglerMonitor()
        let activity = DeviceActivityName("testActivity")
        let event = DeviceActivityEvent.Name("testEvent")
        
        monitor.eventDidReachThreshold(event, activity: activity)
        
        // We can't easily verify the side effects here,
        // but we can ensure the method doesn't crash
    }
} 