import SwiftUI

struct ProjectEditView: View {
    let project: Project?
    let onSave: (Project) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var viewModel: ProjectEditViewModel
    
    init(project: Project?, onSave: @escaping (Project) -> Void) {
        self.project = project
        self.onSave = onSave
        _viewModel = StateObject(wrappedValue: ProjectEditViewModel(project: project))
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Project name", text: $viewModel.name)
                }
                
                Section {
                    Picker("Color", selection: $viewModel.selectedColor) {
                        ForEach(Project.availableColors, id: \.self) { color in
                            HStack {
                                Circle()
                                    .fill(Color(color))
                                    .frame(width: 20, height: 20)
                                Text(color.capitalized)
                            }
                            .tag(color)
                        }
                    }
                }
                
                Section {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                        ForEach(Project.availableIcons, id: \.self) { icon in
                            Button {
                                withAnimation {
                                    viewModel.selectedIcon = icon
                                }
                            } label: {
                                VStack {
                                    Image(systemName: icon)
                                        .font(.title2)
                                        .foregroundColor(viewModel.selectedIcon == icon ? Color(viewModel.selectedColor) : .secondary)
                                }
                                .frame(width: 60, height: 60)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(viewModel.selectedIcon == icon ? Color(viewModel.selectedColor).opacity(0.1) : Color(.systemGray6))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(viewModel.selectedIcon == icon ? Color(viewModel.selectedColor) : Color.clear, lineWidth: 2)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Icon")
                }
            }
            .navigationTitle(project == nil ? "New Project" : "Edit Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let savedProject = viewModel.saveProject()
                        onSave(savedProject)
                        dismiss()
                    }
                    .disabled(viewModel.isSaveDisabled)
                }
            }
        }
    }
}


