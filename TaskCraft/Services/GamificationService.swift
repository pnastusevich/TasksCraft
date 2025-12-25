import Foundation
import Combine
import SwiftUI

@MainActor
final class GamificationService: ObservableObject {
    static let shared = GamificationService()
    
    private let storageService = StorageService.shared
    
    private init() {}
    
    func completeTask(_ task: TodoTask) async {
        var profile = storageService.appData.userProfile
        var updatedTask = task
        
        let baseXP = 10
        let priorityMultiplier: Int
        switch task.priority {
        case .low: priorityMultiplier = 1
        case .medium: priorityMultiplier = 2
        case .high: priorityMultiplier = 3
        }
        
        var xpGained = baseXP * priorityMultiplier
        
        if task.isOverdue {
            xpGained = max(1, xpGained / 2)
        }
        
        updatedTask.isCompleted = true
        updatedTask.completedAt = Date()
        await storageService.updateTask(updatedTask)
        
        profile.totalTasksCompleted += 1
        profile.xp += xpGained
        
        let xpForNextLevel = profile.xpForNextLevel
        if profile.xp >= xpForNextLevel {
            profile.level += 1
            AppLogger.info("Level up! New level: \(profile.level)", category: .gamification)
        }
        
        let today = Calendar.current.startOfDay(for: Date())
        if let lastActivity = profile.lastActivityDate {
            let lastActivityDay = Calendar.current.startOfDay(for: lastActivity)
            let daysSince = Calendar.current.dateComponents([.day], from: lastActivityDay, to: today).day ?? 0
            
            if daysSince == 0 {
            } else if daysSince == 1 {
                profile.currentStreak += 1
                profile.longestStreak = max(profile.longestStreak, profile.currentStreak)
                
                let streakBonus = min(profile.currentStreak * 5, 50)
                xpGained += streakBonus
                profile.xp += streakBonus
            } else {
                profile.currentStreak = 1
            }
        } else {
            profile.currentStreak = 1
        }
        
        profile.lastActivityDate = Date()
        
        checkAchievements(profile: &profile)
        
        await storageService.updateUserProfile(profile)
        
        AppLogger.info("Task completed. XP gained: \(xpGained)", category: .gamification)
    }
    
    func addFocusTime(_ minutes: Int) async {
        var profile = storageService.appData.userProfile
        profile.totalFocusMinutes += minutes
        await storageService.updateUserProfile(profile)
    }
    
    private func checkAchievements(profile: inout UserProfile) {
        var newAchievements: [String] = []
        
        if profile.totalTasksCompleted == 1 && !profile.unlockedAchievements.contains("first_task") {
            profile.unlockedAchievements.insert("first_task")
            newAchievements.append("first_task")
        }
        
        if profile.totalTasksCompleted >= 10 && !profile.unlockedAchievements.contains("tasks_10") {
            profile.unlockedAchievements.insert("tasks_10")
            newAchievements.append("tasks_10")
        }
        if profile.totalTasksCompleted >= 50 && !profile.unlockedAchievements.contains("tasks_50") {
            profile.unlockedAchievements.insert("tasks_50")
            newAchievements.append("tasks_50")
        }
        if profile.totalTasksCompleted >= 100 && !profile.unlockedAchievements.contains("tasks_100") {
            profile.unlockedAchievements.insert("tasks_100")
            newAchievements.append("tasks_100")
        }
        if profile.totalTasksCompleted >= 500 && !profile.unlockedAchievements.contains("tasks_500") {
            profile.unlockedAchievements.insert("tasks_500")
            newAchievements.append("tasks_500")
        }
        
        if profile.currentStreak >= 3 && !profile.unlockedAchievements.contains("streak_3") {
            profile.unlockedAchievements.insert("streak_3")
            newAchievements.append("streak_3")
        }
        if profile.currentStreak >= 7 && !profile.unlockedAchievements.contains("streak_7") {
            profile.unlockedAchievements.insert("streak_7")
            newAchievements.append("streak_7")
        }
        if profile.currentStreak >= 30 && !profile.unlockedAchievements.contains("streak_30") {
            profile.unlockedAchievements.insert("streak_30")
            newAchievements.append("streak_30")
        }
        
        if profile.totalFocusMinutes >= 60 && !profile.unlockedAchievements.contains("focus_60") {
            profile.unlockedAchievements.insert("focus_60")
            newAchievements.append("focus_60")
        }
        if profile.totalFocusMinutes >= 300 && !profile.unlockedAchievements.contains("focus_300") {
            profile.unlockedAchievements.insert("focus_300")
            newAchievements.append("focus_300")
        }
        
        if profile.level >= 5 && !profile.unlockedAchievements.contains("level_5") {
            profile.unlockedAchievements.insert("level_5")
            newAchievements.append("level_5")
        }
        if profile.level >= 10 && !profile.unlockedAchievements.contains("level_10") {
            profile.unlockedAchievements.insert("level_10")
            newAchievements.append("level_10")
        }
        if profile.level >= 20 && !profile.unlockedAchievements.contains("level_20") {
            profile.unlockedAchievements.insert("level_20")
            newAchievements.append("level_20")
        }
        
        if !newAchievements.isEmpty {
            AppLogger.info("New achievements unlocked: \(newAchievements.joined(separator: ", "))", category: .gamification)
        }
    }
}


