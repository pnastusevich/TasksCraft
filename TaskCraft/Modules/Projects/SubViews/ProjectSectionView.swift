
import SwiftUI

struct ProjectSectionView: View {
    let project: Project
    let tasks: [TodoTask]
    let completionPercentage: Double
    let isCollapsed: Bool
    let onToggleCollapse: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: project.icon)
                        .foregroundColor(Color(project.color))
                        .font(.title2)
                        .frame(width: 32, height: 32)
                    
                    Button {
                        onToggleCollapse()
                    } label: {
                        HStack {
                            Text(project.name)
                                .font(.headline)
                            Spacer()
                            Image(systemName: isCollapsed ? "chevron.down" : "chevron.up")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
                
                ProgressView(value: completionPercentage)
                    .progressViewStyle(.linear)
                
                HStack {
                    Text("\(tasks.filter { $0.isCompleted }.count) of \(tasks.count) completed")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(completionPercentage * 100))%")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                }
                
                if !isCollapsed {
                    ForEach(tasks) { task in
                        SimpleTaskRowView(task: task)
                        .padding(.leading, 8)
                    }
                }
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
            .contextMenu {
                Button {
                    onEdit()
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
    }
}

