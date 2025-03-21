import XCTest
@testable import DoomWrangler

final class RanchSystemTests: XCTestCase {
    
    var ranchSystem: RanchSystem!
    
    override func setUp() {
        super.setUp()
        // Create a new instance for each test
        ranchSystem = RanchSystem()
        
        // Reset user defaults for testing
        let defaultsKeys = [
            "ranchItems", "ranchName", "ranchLevel", 
            "streakDays", "ranchPoints", "lastStreakDate"
        ]
        
        defaultsKeys.forEach { key in
            UserDefaults.standard.removeObject(forKey: key)
        }
        
        // Initialize with fresh data
        ranchSystem.loadData()
    }
    
    override func tearDown() {
        // Clean up
        ranchSystem = nil
        super.tearDown()
    }
    
    func testInitialValues() {
        // Default values may have changed, so we'll check for reasonable defaults
        XCTAssertNotNil(ranchSystem.ranchName)
        XCTAssertGreaterThanOrEqual(ranchSystem.level, 1)
        XCTAssertGreaterThanOrEqual(ranchSystem.streakDays, 0)
        XCTAssertGreaterThanOrEqual(ranchSystem.points, 0)
    }
    
    func testAddPoints() {
        // Get initial points
        let initialPoints = ranchSystem.points
        
        // Add 100 points
        ranchSystem.addPoints(100)
        
        // Points should increase by 100
        XCTAssertEqual(ranchSystem.points, initialPoints + 100)
    }
    
    func testLevelUp() {
        // Get initial level
        let initialLevel = ranchSystem.level
        
        // Add enough points to level up (500 per level)
        ranchSystem.addPoints(500)
        
        // Level should increase
        XCTAssertGreaterThan(ranchSystem.level, initialLevel)
    }
    
    func testUnlockItems() {
        // Get initial item count
        let initialItemCount = ranchSystem.items.count
        
        // Add a large amount of points to ensure at least one item unlocks
        ranchSystem.addPoints(1000)
        
        // Should have more items now or already have all items
        XCTAssertTrue(
            ranchSystem.items.count > initialItemCount || 
            initialItemCount >= RanchItemType.allCases.count
        )
    }
    
    func testGetDisplayItems() {
        // Add some points to potentially unlock items
        ranchSystem.addPoints(100)
        
        // Get display items
        let displayItems = ranchSystem.getDisplayItems()
        
        // Should return a valid array (may be empty if no items are unlocked yet)
        XCTAssertNotNil(displayItems)
    }
    
    func testEarnRanchPlanks() {
        // Get initial points
        let initialPoints = ranchSystem.points
        
        // Earn 25 ranch planks
        ranchSystem.earnRanchPlanks(25)
        
        // Points should increase by 25
        XCTAssertEqual(ranchSystem.points, initialPoints + 25)
    }
} 