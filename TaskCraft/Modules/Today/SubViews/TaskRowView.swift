import SwiftUI

struct TaskRowView: View {
    let task: TodoTask
    let onComplete: () -> Void
    let onMoveToTomorrow: () -> Void
    let onStartTimer: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Button {
                onComplete()
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(task.isCompleted ? .green : .secondary)
                    .font(.title3)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .strikethrough(task.isCompleted)
                    .foregroundColor(task.isCompleted ? .secondary : .primary)
                
                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                HStack(spacing: 8) {
                    PriorityBadge(priority: task.priority)
                    
                    if task.isOverdue && !task.isCompleted {
                        Label("Overdue", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption2)
                            .foregroundColor(.red)
                    }
                    
                    if task.pomodoroCompleted > 0 {
                        Label("\(task.pomodoroCompleted)", systemImage: "timer")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            Button {
                onStartTimer()
            } label: {
                Image(systemName: "timer")
                    .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}

