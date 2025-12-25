import Combine
import SwiftUI
@MainActor
final class ProjectsViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var tasksByProject: [UUID: [TodoTask]] = [:]
    @Published var collapsedProjects: Set<UUID> = []
    
    private let storageService = StorageService.shared
    
    var onAddProject: (() -> Void)?
    var onEditProject: ((Project) -> Void)?
    
    init() {
        Task {
            await loadData()
        }
    }
    
    func loadData() async {
        projects = storageService.appData.projects.sorted { $0.createdAt > $1.createdAt }
        
        var grouped: [UUID: [TodoTask]] = [:]
        for task in storageService.appData.tasks {
            if let projectId = task.projectId {
                grouped[projectId, default: []].append(task)
            }
        }
        
        tasksByProject = grouped.mapValues { tasks in
            tasks.sorted { task1, task2 in
                if task1.isCompleted != task2.isCompleted {
                    return !task1.isCompleted
                }
                return task1.createdAt > task2.createdAt
            }
        }
    }
    
    func addProject(_ project: Project) async {
        await storageService.addProject(project)
        await loadData()
    }
    
    func updateProject(_ project: Project) async {
        await storageService.updateProject(project)
        await loadData()
    }
    
    func deleteProject(_ project: Project) async {
        await storageService.deleteProject(project)
        await loadData()
    }
    
    func toggleCollapse(_ projectId: UUID) {
        if collapsedProjects.contains(projectId) {
            collapsedProjects.remove(projectId)
        } else {
            collapsedProjects.insert(projectId)
        }
    }
    
    func projectCompletionPercentage(_ project: Project) -> Double {
        guard let tasks = tasksByProject[project.id], !tasks.isEmpty else { return 0 }
        let completed = tasks.filter { $0.isCompleted }.count
        let progress = Double(completed) / Double(tasks.count)
        return min(max(progress, 0), 1)
    }
    
    func tasksForProject(_ project: Project) -> [TodoTask] {
        tasksByProject[project.id] ?? []
    }
    
    func showAddProject() {
        onAddProject?()
    }
    
    func showEditProject(_ project: Project) {
        onEditProject?(project)
    }
}


