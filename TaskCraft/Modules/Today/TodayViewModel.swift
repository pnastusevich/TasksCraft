import Combine
import SwiftUI

@MainActor
final class TodayViewModel: ObservableObject {
    @Published var tasks: [TodoTask] = []
    
    private let storageService = StorageService.shared
    private let gamificationService = GamificationService.shared
    
    var onAddTask: (() -> Void)?
    var onEditTask: ((TodoTask) -> Void)?
    var onShowTimer: ((TodoTask) -> Void)?
    
    init() {
        Task {
            await loadTodayTasks()
        }
    }
    
    func loadTodayTasks() async {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        tasks = storageService.appData.tasks.filter { task in
            guard let scheduledDate = task.scheduledDate else { return false }
            let taskDay = Calendar.current.startOfDay(for: scheduledDate)
            return taskDay >= today && taskDay < tomorrow
        }
        .sorted { task1, task2 in
            if task1.isCompleted != task2.isCompleted {
                return !task1.isCompleted
            }
            if task1.priority != task2.priority {
                return task1.priority == .high && task2.priority != .high
            }
            return task1.createdAt > task2.createdAt
        }
    }
    
    func addTask(_ task: TodoTask) async {
        await storageService.addTask(task)
        await loadTodayTasks()
    }
    
    func updateTask(_ task: TodoTask) async {
        await storageService.updateTask(task)
        await loadTodayTasks()
    }
    
    func deleteTask(_ task: TodoTask) async {
        await storageService.deleteTask(task)
        await loadTodayTasks()
    }
    
    func completeTask(_ task: TodoTask) async {
        await gamificationService.completeTask(task)
        await loadTodayTasks()
    }
    
    func moveToTomorrow(_ task: TodoTask) async {
        var updatedTask = task
        if let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) {
            updatedTask.scheduledDate = Calendar.current.startOfDay(for: tomorrow)
        }
        await updateTask(updatedTask)
    }
    
    var todayProgress: Double {
        guard !tasks.isEmpty else { return 0 }
        let completed = tasks.filter { $0.isCompleted }.count
        let progress = Double(completed) / Double(tasks.count)
        return min(max(progress, 0), 1)
    }
    
    var completedCount: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    var totalCount: Int {
        tasks.count
    }
    
    func showAddTask() {
        onAddTask?()
    }
    
    func showEditTask(_ task: TodoTask) {
        onEditTask?(task)
    }
    
    func showPomodoroTimer(for task: TodoTask) {
        onShowTimer?(task)
    }
    
    func handleCompleteTask(_ task: TodoTask) {
        Task {
            await completeTask(task)
        }
    }
    
    func handleMoveToTomorrow(_ task: TodoTask) {
        Task {
            await moveToTomorrow(task)
        }
    }
    
    func handleDeleteTasks(at indexSet: IndexSet) {
        Task {
            for index in indexSet {
                await deleteTask(tasks[index])
            }
        }
    }
}


