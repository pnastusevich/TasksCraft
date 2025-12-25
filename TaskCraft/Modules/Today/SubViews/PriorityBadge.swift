import SwiftUI


struct PriorityBadge: View {
    let priority: TodoTask.Priority
    
    var body: some View {
        Text(priority.displayName)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(colorForPriority(priority).opacity(0.2))
            .foregroundColor(colorForPriority(priority))
            .cornerRadius(4)
    }
    
    private func colorForPriority(_ priority: TodoTask.Priority) -> Color {
        switch priority {
        case .low: return .blue
        case .medium: return .orange
        case .high: return .red
        }
    }
}
