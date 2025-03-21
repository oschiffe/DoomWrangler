import Foundation
import SwiftUI
import FamilyControls
import ManagedSettings

// Extension to make ApplicationToken identifiable
extension ApplicationToken: @retroactive Identifiable {
    public var id: String {
        return self.hashValue.description
    }
}

// Model for managing application selections
struct ActivitySelection {
    var familyActivity = FamilyActivitySelection()
    
    // Constructor with FamilyActivitySelection
    init(familyActivity: FamilyActivitySelection) {
        self.familyActivity = familyActivity
    }
    
    // Default constructor with empty FamilyActivitySelection
    init() {
        self.familyActivity = FamilyActivitySelection()
    }
    
    // Constructor with array of application tokens
    init(tokens: [ApplicationToken]) {
        var selection = FamilyActivitySelection()
        tokens.forEach { token in
            selection.applicationTokens.insert(token)
        }
        self.familyActivity = selection
    }
    
    // Check if selection is empty
    var isEmpty: Bool {
        return familyActivity.applicationTokens.isEmpty
    }
    
    // Get count of selected apps
    var count: Int {
        return familyActivity.applicationTokens.count
    }
    
    // Get application tokens
    var applicationTokens: Set<ApplicationToken> {
        return familyActivity.applicationTokens
    }
}

// Stats system for tracking app usage statistics
@MainActor
class StatsSystem: ObservableObject {
    @Published var dailyGoalMet: Bool = false
    @Published var streakCount: Int = 0
    @Published var totalBreaksCompleted: Int = 0
    @Published var totalScreenTimeReduced: TimeInterval = 0
    
    // Add a new completed break
    func addCompletedBreak() {
        totalBreaksCompleted += 1
        objectWillChange.send()
    }
    
    // Update daily goal status
    func updateDailyGoalStatus(met: Bool) {
        dailyGoalMet = met
        if met {
            streakCount += 1
        } else {
            streakCount = 0
        }
        objectWillChange.send()
    }
    
    // Add reduced screen time
    func addReducedScreenTime(minutes: TimeInterval) {
        totalScreenTimeReduced += minutes
        objectWillChange.send()
    }
} 