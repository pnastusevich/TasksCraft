import SwiftUI

struct TaskDetailView: View {
    let initialTask: TodoTask
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var viewModel: TaskDetailViewModel
    @StateObject private var shareService = ShareService.shared
    @ObservedObject private var storageService = StorageService.shared
    
    private var currentTask: TodoTask? {
        storageService.appData.tasks.first(where: { $0.id == initialTask.id })
    }
    
    init(task: TodoTask) {
        self.initialTask = task
        _viewModel = StateObject(wrappedValue: TaskDetailViewModel(task: task))
    }
    
    var body: some View {
        Group {
            if let task = currentTask {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(task.title.isEmpty ? "Untitled Task" : task.title)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            if task.isCompleted {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.title2)
                            }
                        }
                        
                        HStack(spacing: 12) {
                            PriorityBadge(priority: task.priority)
                            
                            if task.isOverdue && !task.isCompleted {
                                Label("Overdue", systemImage: "exclamationmark.triangle.fill")
                                    .font(.caption)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    Divider()
                    
                    if !task.notes.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text(task.notes)
                                .font(.body)
                        }
                        .padding(.horizontal)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Time Information")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            InfoRow(
                                icon: "timer",
                                title: "Pomodoro Duration",
                                value: "\(task.pomodoroMinutes) minutes"
                            )
                            
                            if task.pomodoroCompleted > 0 {
                                InfoRow(
                                    icon: "checkmark.circle.fill",
                                    title: "Completed Pomodoros",
                                    value: "\(task.pomodoroCompleted)"
                                )
                            }
                            
                            if let dueDate = task.dueDate {
                                InfoRow(
                                    icon: "calendar",
                                    title: "Due Date",
                                    value: viewModel.formatDate(dueDate)
                                )
                            }
                            
                            if let scheduledDate = task.scheduledDate {
                                InfoRow(
                                    icon: "clock",
                                    title: "Scheduled Date",
                                    value: viewModel.formatDate(scheduledDate)
                                )
                            }
                            
                            if let completedAt = task.completedAt {
                                InfoRow(
                                    icon: "checkmark.circle",
                                    title: "Completed At",
                                    value: viewModel.formatDate(completedAt)
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    VStack(spacing: 12) {
                        Button {
                            if let task = currentTask {
                                coordinator.presentSheet(.pomodoroTimer(task))
                            }
                        } label: {
                            HStack {
                                Image(systemName: "timer")
                                Text("Start Pomodoro Timer")
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        
                        Button {
                            if let task = currentTask {
                                coordinator.presentSheet(.editTask(task))
                            }
                        } label: {
                            HStack {
                                Image(systemName: "pencil")
                                Text("Edit Task")
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemGray5))
                            .foregroundColor(.primary)
                            .cornerRadius(12)
                        }
                        
                        Button {
                            if let task = currentTask {
                                shareService.shareTask(task)
                            }
                        } label: {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share Task")
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemGray5))
                            .foregroundColor(.primary)
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
                .navigationTitle("Task Details")
                .navigationBarTitleDisplayMode(.inline)
            } else {
                Text("Task not found")
                    .foregroundColor(.secondary)
                    .navigationTitle("Task Details")
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
            .sheet(isPresented: $shareService.isPresentingShareSheet) {
                TaskShareSheet(items: shareService.currentShareItems.isEmpty ? shareService.shareItems : shareService.currentShareItems, isPresented: $shareService.isPresentingShareSheet)
            }
            .onReceive(NotificationCenter.default.publisher(for: .init("TaskDataChanged"))) { _ in
                if let task = currentTask {
                    viewModel.refreshTask(task)
                }
            }
            .onChange(of: currentTask) { newTask in
                if let task = newTask {
                    viewModel.refreshTask(task)
                }
            }
    }
}

