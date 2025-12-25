
import SwiftUI

struct TaskListView: View {
    let date: Date
    let tasks: [TodoTask]
    @EnvironmentObject private var coordinator: AppCoordinator
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(formattedDate)
                .font(.headline)
                .padding(.horizontal)
                .padding(.vertical, 8)
            
            if tasks.isEmpty {
                Text("No tasks for this day")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
                    .frame(minHeight: 100)
            } else {
                ForEach(tasks) { task in
                    Button {
                        coordinator.navigate(to: .taskDetail(task), in: .planner)
                    } label: {
                        PlannerTaskRowView(task: task)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)
                    Divider()
                }
            }
        }
    }
}

struct PlannerTaskRowView: View {
    let task: TodoTask
    
    var body: some View {
            HStack(spacing: 12) {
                Circle()
                    .fill(priorityColor(for: task.priority))
                    .frame(width: 12, height: 12)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .strikethrough(task.isCompleted)
                    
                    HStack(spacing: 8) {
                        if task.pomodoroMinutes > 0 {
                            Label("\(task.pomodoroMinutes) min", systemImage: "timer")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        if task.isOverdue && !task.isCompleted {
                            Label("Overdue", systemImage: "exclamationmark.triangle.fill")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                }
                
                Spacer()
                
                if task.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 8)
    }
    
    private func priorityColor(for priority: TodoTask.Priority) -> Color {
        switch priority {
        case .low: return .blue
        case .medium: return .orange
        case .high: return .red
        }
    }
}
