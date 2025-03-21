import Foundation
import Combine
import SwiftUI

// Enum for different ranch item types
enum RanchItemType: String, Codable, CaseIterable {
    case cow = "Cow"
    case horse = "Horse"
    case chicken = "Chicken"
    case pig = "Pig"
    case sheep = "Sheep"
    case barn = "Barn"
    case windmill = "Windmill"
    case fence = "Fence"
    
    // Get the image name for each type
    var imageName: String {
        switch self {
        case .cow: return "cow"
        case .horse: return "horse"
        case .chicken: return "chicken"
        case .pig: return "pig"
        case .sheep: return "sheep"
        case .barn: return "barn"
        case .windmill: return "windmill"
        case .fence: return "fence"
        }
    }
    
    // Get description text for each type
    var description: String {
        switch self {
        case .cow: return "Produces milk and helps maintain your ranch."
        case .horse: return "Faster movement around your ranch."
        case .chicken: return "Lays eggs daily for bonus points."
        case .pig: return "Finds valuable items while digging."
        case .sheep: return "Produces wool for bonus points."
        case .barn: return "Stores ranch supplies and protects animals."
        case .windmill: return "Generates energy for your ranch."
        case .fence: return "Keeps your ranch secure and organized."
        }
    }
    
    // Get primary color for each type
    var primaryColor: Color {
        switch self {
        case .cow: return Color.white
        case .horse: return Color.brown
        case .chicken: return Color.white
        case .pig: return Color.pink
        case .sheep: return Color.white
        case .barn: return Color.red
        case .windmill: return Color.gray
        case .fence: return Color(hex: "8B4513") // Brown
        }
    }
    
    // Get secondary color for each type
    var secondaryColor: Color {
        switch self {
        case .cow: return Color.black
        case .horse: return Color.black
        case .chicken: return Color.red
        case .pig: return Color.black
        case .sheep: return Color.black
        case .barn: return Color.white
        case .windmill: return Color.white
        case .fence: return Color.black
        }
    }
    
    // Get unlock point requirement for each type
    var unlockRequirement: Int {
        switch self {
        case .chicken: return 50
        case .cow: return 100
        case .horse: return 250
        case .pig: return 400
        case .sheep: return 600
        case .fence: return 800
        case .windmill: return 1000
        case .barn: return 1500
        }
    }
}

// Structure for ranch items
struct RanchItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var type: RanchItemType
    var dateAcquired = Date()
    var level: Int = 1
    
    // Upgrade the ranch item
    mutating func upgrade() {
        level += 1
    }
    
    // Initialize with required properties
    init(id: UUID = UUID(), name: String, type: RanchItemType, dateAcquired: Date = Date(), level: Int = 1) {
        self.id = id
        self.name = name
        self.type = type
        self.dateAcquired = dateAcquired
        self.level = level
    }
}

// Main ranch system class
class RanchSystem: ObservableObject {
    // Published properties for UI updates
    @Published var items: [RanchItem] = []
    @Published var ranchName: String = "Dream Ranch"
    @Published var level: Int = 1
    @Published var streakDays: Int = 0
    @Published var points: Int = 0
    
    // Keys for UserDefaults
    private let itemsKey = "ranchItems"
    private let nameKey = "ranchName"
    private let levelKey = "ranchLevel"
    private let streakKey = "streakDays"
    private let pointsKey = "ranchPoints"
    private let lastStreakDateKey = "lastStreakDate"
    
    init() {
        loadData()
    }
    
    // MARK: - Data Management
    
    // Load saved data
    func loadData() {
        if let data = UserDefaults.standard.data(forKey: itemsKey),
           let savedItems = try? JSONDecoder().decode([RanchItem].self, from: data) {
            items = savedItems
        }
        
        ranchName = UserDefaults.standard.string(forKey: nameKey) ?? "Dream Ranch"
        level = UserDefaults.standard.integer(forKey: levelKey)
        if level == 0 { level = 1 } // Ensure minimum level of 1
        
        streakDays = UserDefaults.standard.integer(forKey: streakKey)
        points = UserDefaults.standard.integer(forKey: pointsKey)
    }
    
    // Save data
    func saveData() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: itemsKey)
        }
        
        UserDefaults.standard.set(ranchName, forKey: nameKey)
        UserDefaults.standard.set(level, forKey: levelKey)
        UserDefaults.standard.set(streakDays, forKey: streakKey)
        UserDefaults.standard.set(points, forKey: pointsKey)
    }
    
    // Add points to the ranch
    func addPoints(_ amount: Int, reason: String = "Daily activity") {
        points += amount
        
        // Check for level up (every 500 points)
        if points >= level * 500 {
            level += 1
        }
        
        // Check for new unlockable items
        checkForUnlocks()
        
        saveData()
    }
    
    // Update daily streak
    func updateDailyStreak() {
        let calendar = Calendar.current
        let now = Date()
        
        if let lastDate = UserDefaults.standard.object(forKey: lastStreakDateKey) as? Date {
            // Check if last update was yesterday
            if calendar.isDateInYesterday(lastDate) {
                streakDays += 1
                
                // Bonus points for maintaining streak
                let streakBonus = min(streakDays * 5, 50) // Cap at 50 points
                addPoints(streakBonus, reason: "Streak bonus")
            } 
            // If not yesterday and not today, reset streak
            else if !calendar.isDateInToday(lastDate) {
                streakDays = 1
            }
        } else {
            // First time, start streak at 1
            streakDays = 1
        }
        
        // Save current date as last streak date
        UserDefaults.standard.set(now, forKey: lastStreakDateKey)
        saveData()
    }
    
    // Check for new unlockable items
    private func checkForUnlocks() {
        for type in RanchItemType.allCases {
            // Check if we have enough points to unlock this type
            if points >= type.unlockRequirement {
                // Check if we already have this item type
                if !items.contains(where: { $0.type == type }) {
                    // Generate a name based on the type
                    let name = generateNameForType(type)
                    
                    // Unlock the new item
                    let newItem = RanchItem(name: name, type: type)
                    items.append(newItem)
                }
            }
        }
    }
    
    // Generate a name for a new ranch item based on its type
    private func generateNameForType(_ type: RanchItemType) -> String {
        let cowNames = ["Bessie", "Daisy", "Buttercup", "Spot", "Mooey", "Milky"]
        let horseNames = ["Thunder", "Shadow", "Spirit", "Blaze", "Star", "Lightning"]
        let chickenNames = ["Clucky", "Feathers", "Nugget", "Peck", "Sunny", "Hen-rietta"]
        let pigNames = ["Porky", "Hamlet", "Bacon", "Wilbur", "Pinky", "Truffle"]
        let sheepNames = ["Woolly", "Fluffy", "Baa-bara", "Cotton", "Shear", "Lambchop"]
        let barnNames = ["Big Red", "Shelter", "Homestead", "Hay Haven", "Stable"]
        let windmillNames = ["Windy", "Spinner", "Breeze", "Whirly", "Gusty"]
        let fenceNames = ["Boundary", "Perimeter", "Border", "Enclosure", "Fence-tastic"]
        
        switch type {
        case .cow:
            return cowNames.randomElement() ?? "Cow"
        case .horse:
            return horseNames.randomElement() ?? "Horse"
        case .chicken:
            return chickenNames.randomElement() ?? "Chicken"
        case .pig:
            return pigNames.randomElement() ?? "Pig"
        case .sheep:
            return sheepNames.randomElement() ?? "Sheep"
        case .barn:
            return barnNames.randomElement() ?? "Barn"
        case .windmill:
            return windmillNames.randomElement() ?? "Windmill"
        case .fence:
            return fenceNames.randomElement() ?? "Fence"
        }
    }
    
    // Get items for display
    func getDisplayItems() -> [RanchItem] {
        return items.sorted { itemA, itemB in
            // Sort by level first, then by acquisition date
            if itemA.level != itemB.level {
                return itemA.level > itemB.level
            } else {
                return itemA.dateAcquired < itemB.dateAcquired
            }
        }
    }
    
    // Add ranch planks as a reward
    func earnRanchPlanks(_ amount: Int) {
        print("Earned \(amount) ranch planks!")
        addPoints(amount, reason: "Ranch planks reward")
        
        // Notify the user about the reward
        NotificationCenter.default.post(
            name: NSNotification.Name("RanchPlanksEarned"),
            object: nil,
            userInfo: ["amount": amount]
        )
    }
} 