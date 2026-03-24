import Foundation
import SwiftUI
import FamilyControls
import ManagedSettings
import DeviceActivity

// Shared constants used by the app target for app-group communication and monitoring names.
enum AppGroup {
    static let identifier = "group.com.doomteem.DoomWrangler"
}

enum SharedDefaultsKey {
    static let selectedApps = "selectedApps"
    static let shouldShowCowboyAnimation = "shouldShowCowboyAnimation"
    static let lastLimitReachedTime = "lastLimitReachedTime"
    static let pendingNotificationType = "pendingNotificationType"
}

enum MonitoringConfig {
    static let activityName = DeviceActivityName("DoomWranglerMonitoring")
}

// Enum for time frame selection in stats
enum TimeFrame: String, CaseIterable {
    case today = "Today"
    case week = "Week"
    case month = "Month"
    case allTime = "All Time"
}

// Model for managing application selections
struct ActivitySelection: Codable {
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

// Model for a daily stats snapshot
struct DailyStats: Codable, Identifiable {
    var id: String { date }
    let date: String
    let screenTimeInSeconds: Int
    let pointsEarned: Int
}

// Stats system for tracking and retrieving app usage statistics
@MainActor
class StatsSystem: ObservableObject {
    @Published private(set) var history: [DailyStats] = []
    
    private let historyKey = "statsHistory"

    init() {
        loadHistory()
    }

    func recordToday(screenTime: TimeInterval, points: Int) {
        let today = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: today)
        
        // Remove today's record if it exists
        history.removeAll { $0.date == dateString }
        
        // Add new record for today
        let todayStats = DailyStats(date: dateString, screenTimeInSeconds: Int(screenTime), pointsEarned: points)
        history.append(todayStats)
        
        saveHistory()
    }
    
    private func saveHistory() {
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }
    
    private func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decodedHistory = try? JSONDecoder().decode([DailyStats].self, from: data) {
            self.history = decodedHistory
        }
    }

    func stats(for timeFrame: TimeFrame) -> (time: String, points: Int) {
        let calendar = Calendar.current
        let today = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today)!
        let monthAgo = calendar.date(byAdding: .month, value: -1, to: today)!

        let relevantHistory = history.filter {
            guard let date = DateFormatter().date(from: $0.date) else { return false }
            switch timeFrame {
            case .today:
                return calendar.isDateInToday(date)
            case .week:
                return date >= weekAgo
            case .month:
                return date >= monthAgo
            case .allTime:
                return true
            }
        }
        
        let totalSeconds = relevantHistory.reduce(0) { $0 + $1.screenTimeInSeconds }
        let totalPoints = relevantHistory.reduce(0) { $0 + $1.pointsEarned }
        
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        
        let timeString = "\(hours)h \(minutes)m"
        
        return (time: timeString, points: totalPoints)
    }
} 