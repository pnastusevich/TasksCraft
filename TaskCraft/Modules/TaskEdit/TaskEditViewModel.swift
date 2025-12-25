import SwiftUI
import Combine

@MainActor
final class TaskEditViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var notes: String = ""
    @Published var priority: TodoTask.Priority = .medium
    @Published var scheduledDate: Date = Calendar.current.startOfDay(for: Date())
    @Published var hasScheduledDate: Bool = true
    @Published var dueDate: Date?
    @Published var hasDueDate: Bool = false
    @Published var selectedProjectId: UUID?
    @Published var pomodoroMinutes: Int = 25
    
    private let storageService = StorageService.shared
    private let task: TodoTask?
    
    var projects: [Project] {
        storageService.appData.projects
    }
    
    var isSaveDisabled: Bool {
        title.isEmpty
    }
    
    init(task: TodoTask?) {
        self.task = task
        loadTaskData()
    }
    
    func loadTaskData() {
        if let task = task {
            title = task.title
            notes = task.notes
            priority = task.priority
            scheduledDate = task.scheduledDate ?? Calendar.current.startOfDay(for: Date())
            hasScheduledDate = task.scheduledDate != nil
            dueDate = task.dueDate
            hasDueDate = task.dueDate != nil
            selectedProjectId = task.projectId
            pomodoroMinutes = task.pomodoroMinutes
        } else {
            scheduledDate = Calendar.current.startOfDay(for: Date())
            hasScheduledDate = true
        }
    }
    
    func saveTask() -> TodoTask {
        let taskId = task?.id ?? UUID()
        
        return TodoTask(
            id: taskId,
            title: title,
            notes: notes,
            priority: priority,
            isCompleted: task?.isCompleted ?? false,
            createdAt: task?.createdAt ?? Date(),
            dueDate: hasDueDate ? dueDate : nil,
            completedAt: task?.completedAt,
            projectId: selectedProjectId,
            scheduledDate: hasScheduledDate ? Calendar.current.startOfDay(for: scheduledDate) : (task?.scheduledDate ?? nil),
            pomodoroMinutes: pomodoroMinutes,
            pomodoroCompleted: task?.pomodoroCompleted ?? 0
        )
    }
}

