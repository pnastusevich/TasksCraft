import SwiftUI
import Combine

@MainActor
final class TaskDetailViewModel: ObservableObject {
    private let storageService = StorageService.shared
    private var currentTask: TodoTask?
    
    init(task: TodoTask) {
        self.currentTask = task
    }
    
    func refreshTask(_ task: TodoTask) {
        currentTask = task
    }
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    func updateTask(_ updatedTask: TodoTask) async {
        await storageService.updateTask(updatedTask)
        NotificationCenter.default.post(name: .init("TaskDataChanged"), object: nil)
    }
}

