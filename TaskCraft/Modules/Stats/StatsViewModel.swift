import Combine
import SwiftUI
@MainActor
final class StatsViewModel: ObservableObject {
    @Published var stats: StatsData = StatsData(
        totalTasksCompleted: 0,
        currentStreak: 0,
        longestStreak: 0,
        totalFocusMinutes: 0,
        tasksByDay: [:],
        tasksByWeekday: [:]
    )
    
    private let storageService = StorageService.shared
    
    init() {
        Task {
            await loadStats()
        }
    }
    
    func loadStats() async {
        let tasks = storageService.appData.tasks
        let profile = storageService.appData.userProfile
        
        stats = StatsData(
            totalTasksCompleted: profile.totalTasksCompleted,
            currentStreak: profile.currentStreak,
            longestStreak: profile.longestStreak,
            totalFocusMinutes: profile.totalFocusMinutes,
            tasksByDay: calculateTasksByDay(tasks: tasks),
            tasksByWeekday: calculateTasksByWeekday(tasks: tasks)
        )
    }
    
    private func calculateTasksByDay(tasks: [TodoTask]) -> [Date: Int] {
        var result: [Date: Int] = [:]
        let calendar = Calendar.current
        
        for task in tasks where task.isCompleted {
            guard let completedAt = task.completedAt else { continue }
            let day = calendar.startOfDay(for: completedAt)
            result[day, default: 0] += 1
        }
        
        return result
    }
    
    private func calculateTasksByWeekday(tasks: [TodoTask]) -> [Int: Int] {
        var result: [Int: Int] = [:]
        let calendar = Calendar.current
        
        for task in tasks where task.isCompleted {
            guard let completedAt = task.completedAt else { continue }
            let weekday = calendar.component(.weekday, from: completedAt)
            result[weekday, default: 0] += 1
        }
        
        return result
    }
    
    var mostProductiveWeekday: String? {
        guard let maxWeekday = stats.tasksByWeekday.max(by: { $0.value < $1.value })?.key else {
            return nil
        }
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.weekdaySymbols[maxWeekday - 1]
    }
}

struct StatsData {
    var totalTasksCompleted: Int
    var currentStreak: Int
    var longestStreak: Int
    var totalFocusMinutes: Int
    var tasksByDay: [Date: Int]
    var tasksByWeekday: [Int: Int]
}


