import Foundation
import CoreData


extension TodoTaskEntity {
    func toTodoTask() -> TodoTask {
        TodoTask(
            id: id ?? UUID(),
            title: title ?? "",
            notes: notes ?? "",
            priority: TodoTask.Priority(rawValue: priority ?? "medium") ?? .medium,
            isCompleted: isCompleted,
            createdAt: createdAt ?? Date(),
            dueDate: dueDate,
            completedAt: completedAt,
            projectId: projectId,
            scheduledDate: scheduledDate,
            pomodoroMinutes: Int(pomodoroMinutes),
            pomodoroCompleted: Int(pomodoroCompleted)
        )
    }
    
    func update(from task: TodoTask) {
        id = task.id
        title = task.title
        notes = task.notes
        priority = task.priority.rawValue
        isCompleted = task.isCompleted
        createdAt = task.createdAt
        dueDate = task.dueDate
        completedAt = task.completedAt
        projectId = task.projectId
        scheduledDate = task.scheduledDate
        pomodoroMinutes = Int32(task.pomodoroMinutes)
        pomodoroCompleted = Int32(task.pomodoroCompleted)
    }
}


extension ProjectEntity {
    func toProject() -> Project {
        Project(
            id: id ?? UUID(),
            name: name ?? "",
            color: color ?? "blue",
            icon: icon ?? "folder",
            createdAt: createdAt ?? Date()
        )
    }
    
    func update(from project: Project) {
        id = project.id
        name = project.name
        color = project.color
        icon = project.icon
        createdAt = project.createdAt
    }
}


extension UserProfileEntity {
    func toUserProfile() -> UserProfile {
        UserProfile(
            level: Int(level),
            xp: Int(xp),
            totalTasksCompleted: Int(totalTasksCompleted),
            currentStreak: Int(currentStreak),
            longestStreak: Int(longestStreak),
            lastActivityDate: lastActivityDate,
            totalFocusMinutes: Int(totalFocusMinutes),
            unlockedAchievements: unlockedAchievements ?? [],
            theme: UserProfile.AppTheme(rawValue: theme ?? "system") ?? .system,
            focusModeEnabled: focusModeEnabled
        )
    }
    
    func update(from profile: UserProfile) {
        level = Int32(profile.level)
        xp = Int32(profile.xp)
        totalTasksCompleted = Int32(profile.totalTasksCompleted)
        currentStreak = Int32(profile.currentStreak)
        longestStreak = Int32(profile.longestStreak)
        lastActivityDate = profile.lastActivityDate
        totalFocusMinutes = Int32(profile.totalFocusMinutes)
        unlockedAchievements = profile.unlockedAchievements
        theme = profile.theme.rawValue
        focusModeEnabled = profile.focusModeEnabled
    }
}

