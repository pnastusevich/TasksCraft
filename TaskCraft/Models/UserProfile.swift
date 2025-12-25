import Foundation

struct UserProfile: Codable {
    var level: Int
    var xp: Int
    var totalTasksCompleted: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastActivityDate: Date?
    var totalFocusMinutes: Int
    var unlockedAchievements: Set<String>
    var theme: AppTheme
    var focusModeEnabled: Bool
    
    enum AppTheme: String, Codable, CaseIterable {
        case light = "light"
        case dark = "dark"
        case system = "system"
        
        var displayName: String {
            switch self {
            case .light: return "Light"
            case .dark: return "Dark"
            case .system: return "System"
            }
        }
    }
    
    init(
        level: Int = 1,
        xp: Int = 0,
        totalTasksCompleted: Int = 0,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastActivityDate: Date? = nil,
        totalFocusMinutes: Int = 0,
        unlockedAchievements: Set<String> = [],
        theme: AppTheme = .system,
        focusModeEnabled: Bool = false
    ) {
        self.level = level
        self.xp = xp
        self.totalTasksCompleted = totalTasksCompleted
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastActivityDate = lastActivityDate
        self.totalFocusMinutes = totalFocusMinutes
        self.unlockedAchievements = unlockedAchievements
        self.theme = theme
        self.focusModeEnabled = focusModeEnabled
    }
    
    var xpForNextLevel: Int {
        level * 100
    }
    
    var xpProgress: Double {
        guard xpForNextLevel > 0 else { return 0 }
        let currentLevelXP = xp % 100
        let progress = Double(currentLevelXP) / 100.0
        return min(max(progress, 0), 1)
    }
}


