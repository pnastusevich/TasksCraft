import SwiftUI
import Combine

@MainActor
class ProjectEditViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var selectedColor: String = "blue"
    @Published var selectedIcon: String = "folder"
    
    private let project: Project?
    
    var isSaveDisabled: Bool {
        name.isEmpty
    }
    
    init(project: Project?) {
        self.project = project
        loadProjectData()
    }
    
    func loadProjectData() {
        if let project = project {
            name = project.name
            selectedColor = project.color
            selectedIcon = project.icon
        }
    }
    
    func saveProject() -> Project {
        Project(
            id: project?.id ?? UUID(),
            name: name,
            color: selectedColor,
            icon: selectedIcon,
            createdAt: project?.createdAt ?? Date()
        )
    }
}

