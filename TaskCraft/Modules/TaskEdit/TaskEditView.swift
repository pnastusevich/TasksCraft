import SwiftUI

struct TaskEditView: View {
    let task: TodoTask?
    let onSave: (TodoTask) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var viewModel: TaskEditViewModel
    
    init(task: TodoTask?, onSave: @escaping (TodoTask) -> Void) {
        self.task = task
        self.onSave = onSave
        _viewModel = StateObject(wrappedValue: TaskEditViewModel(task: task))
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Task title", text: $viewModel.title)
                    TextField("Notes (optional)", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section {
                    Picker("Priority", selection: $viewModel.priority) {
                        ForEach(TodoTask.Priority.allCases, id: \.self) { priority in
                            Text(priority.displayName).tag(priority)
                        }
                    }
                    
                    Toggle("Schedule date", isOn: $viewModel.hasScheduledDate)
                    
                    if viewModel.hasScheduledDate {
                        DatePicker("Task date", selection: $viewModel.scheduledDate, displayedComponents: [.date])
                    }
                    
                    Toggle("Set due date", isOn: $viewModel.hasDueDate)
                    
                    if viewModel.hasDueDate {
                        DatePicker("Due date", selection: Binding(
                            get: { viewModel.dueDate ?? Date() },
                            set: { viewModel.dueDate = $0 }
                        ), displayedComponents: [.date, .hourAndMinute])
                    }
                }
                
                Section {
                    Picker("Project", selection: $viewModel.selectedProjectId) {
                        Text("No project").tag(nil as UUID?)
                        ForEach(viewModel.projects) { project in
                            HStack {
                                Image(systemName: project.icon)
                                    .foregroundColor(Color(project.color))
                                Text(project.name)
                            }
                            .tag(project.id as UUID?)
                        }
                    }
                }
                
                Section {
                    Stepper("Pomodoro: \(viewModel.pomodoroMinutes) min", value: $viewModel.pomodoroMinutes, in: 5...60, step: 5)
                } header: {
                    Text("Focus Time")
                }
            }
            .navigationTitle(task == nil ? "New Task" : "Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let savedTask = viewModel.saveTask()
                        onSave(savedTask)
                        dismiss()
                    }
                    .disabled(viewModel.isSaveDisabled)
                }
            }
        }
    }
}



