import Foundation

struct Achievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String
    
    static let allAchievements: [Achievement] = [
        Achievement(id: "first_task", title: "First Step", description: "Complete your first task", icon: "star.fill"),
        Achievement(id: "streak_3", title: "On Fire", description: "Complete tasks 3 days in a row", icon: "flame.fill"),
        Achievement(id: "streak_7", title: "Week Warrior", description: "Complete tasks 7 days in a row", icon: "calendar"),
        Achievement(id: "streak_30", title: "Month Master", description: "Complete tasks 30 days in a row", icon: "crown.fill"),
        Achievement(id: "tasks_10", title: "Getting Started", description: "Complete 10 tasks", icon: "checkmark.circle.fill"),
        Achievement(id: "tasks_50", title: "Productive", description: "Complete 50 tasks", icon: "checkmark.circle.fill"),
        Achievement(id: "tasks_100", title: "Achiever", description: "Complete 100 tasks", icon: "checkmark.circle.fill"),
        Achievement(id: "tasks_500", title: "Master", description: "Complete 500 tasks", icon: "checkmark.circle.fill"),
        Achievement(id: "focus_60", title: "Focused", description: "Focus for 60 minutes", icon: "timer"),
        Achievement(id: "focus_300", title: "Deep Work", description: "Focus for 300 minutes", icon: "timer"),
        Achievement(id: "level_5", title: "Rising Star", description: "Reach level 5", icon: "star.fill"),
        Achievement(id: "level_10", title: "Expert", description: "Reach level 10", icon: "star.fill"),
        Achievement(id: "level_20", title: "Legend", description: "Reach level 20", icon: "star.fill")
    ]
}


