import Combine
import SwiftUI
import CoreData

@MainActor
final class StorageService: ObservableObject {
    static let shared = StorageService()
    
    private let coreDataStack = CoreDataStack.shared
    
    @Published private(set) var appData: AppData = AppData()
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var lastError: Error?
    
    private init() {
        Task { @MainActor in
            await loadData()
        }
    }
    
    func loadData() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let context = coreDataStack.viewContext
            
            let taskRequest: NSFetchRequest<TodoTaskEntity> = TodoTaskEntity.fetchRequest()
            let taskEntities = try context.fetch(taskRequest)
            let tasks = taskEntities.map { $0.toTodoTask() }
            
            let projectRequest: NSFetchRequest<ProjectEntity> = ProjectEntity.fetchRequest()
            let projectEntities = try context.fetch(projectRequest)
            let projects = projectEntities.map { $0.toProject() }
            
            let profileRequest: NSFetchRequest<UserProfileEntity> = UserProfileEntity.fetchRequest()
            let profileEntities = try context.fetch(profileRequest)
            
            let profile: UserProfile
            if let profileEntity = profileEntities.first {
                profile = profileEntity.toUserProfile()
            } else {
                profile = UserProfile()
                let newProfileEntity = UserProfileEntity(context: context)
                newProfileEntity.update(from: profile)
                try context.save()
            }
            
            appData = AppData(tasks: tasks, projects: projects, userProfile: profile)
            
            AppLogger.info("Data loaded successfully from CoreData", category: .storage)
        } catch {
            AppLogger.error("Failed to load data from CoreData: \(error.localizedDescription)", category: .storage)
            lastError = error
            appData = AppData()
        }
    }
    
    func saveContext() {
        coreDataStack.saveContext()
        NotificationCenter.default.post(name: .init("TaskDataChanged"), object: nil)
    }
    
    func exportData() async -> URL? {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(appData)
            
            let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let exportURL = documentsDirectory.appendingPathComponent("taskcraft_export_\(Date().timeIntervalSince1970).json")
            try data.write(to: exportURL)
            
            AppLogger.info("Data exported successfully", category: .storage)
            return exportURL
        } catch {
            AppLogger.error("Failed to export data: \(error.localizedDescription)", category: .storage)
            lastError = error
            return nil
        }
    }
    
    func resetData() async {
        let context = coreDataStack.viewContext
        
        let taskRequest: NSFetchRequest<NSFetchRequestResult> = TodoTaskEntity.fetchRequest()
        let deleteTasks = NSBatchDeleteRequest(fetchRequest: taskRequest)
        try? context.execute(deleteTasks)
        
        let projectRequest: NSFetchRequest<NSFetchRequestResult> = ProjectEntity.fetchRequest()
        let deleteProjects = NSBatchDeleteRequest(fetchRequest: projectRequest)
        try? context.execute(deleteProjects)
        
        let profileRequest: NSFetchRequest<NSFetchRequestResult> = UserProfileEntity.fetchRequest()
        let deleteProfile = NSBatchDeleteRequest(fetchRequest: profileRequest)
        try? context.execute(deleteProfile)
        
        appData = AppData()
        
        let newProfileEntity = UserProfileEntity(context: context)
        newProfileEntity.update(from: appData.userProfile)
        
        saveContext()
        AppLogger.info("Data reset successfully", category: .storage)
    }
        
    func addTask(_ task: TodoTask) async {
        let context = coreDataStack.viewContext
        
        let entity = TodoTaskEntity(context: context)
        entity.update(from: task)
        
        appData.tasks.append(task)
        saveContext()
        AppLogger.taskCreated(taskId: task.id)
    }
    
    func updateTask(_ task: TodoTask) async {
        let context = coreDataStack.viewContext
        
        let request: NSFetchRequest<TodoTaskEntity> = TodoTaskEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", task.id as CVarArg)
        
        if let entity = try? context.fetch(request).first {
            entity.update(from: task)
            
            if let index = appData.tasks.firstIndex(where: { $0.id == task.id }) {
                appData.tasks[index] = task
            }
            
            saveContext()
        }
    }
    
    func deleteTask(_ task: TodoTask) async {
        let context = coreDataStack.viewContext
        
        let request: NSFetchRequest<TodoTaskEntity> = TodoTaskEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", task.id as CVarArg)
        
        if let entity = try? context.fetch(request).first {
            context.delete(entity)
            appData.tasks.removeAll { $0.id == task.id }
            saveContext()
            AppLogger.taskDeleted(taskId: task.id)
        }
    }
    
    func completeTask(_ task: TodoTask) async {
        var updatedTask = task
        updatedTask.isCompleted = true
        updatedTask.completedAt = Date()
        await updateTask(updatedTask)
        AppLogger.taskCompleted(taskId: task.id)
    }
    
    func addProject(_ project: Project) async {
        let context = coreDataStack.viewContext
        
        let entity = ProjectEntity(context: context)
        entity.update(from: project)
        
        appData.projects.append(project)
        saveContext()
    }
    
    func updateProject(_ project: Project) async {
        let context = coreDataStack.viewContext
        
        let request: NSFetchRequest<ProjectEntity> = ProjectEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", project.id as CVarArg)
        
        if let entity = try? context.fetch(request).first {
            entity.update(from: project)
            
            if let index = appData.projects.firstIndex(where: { $0.id == project.id }) {
                appData.projects[index] = project
            }
            
            saveContext()
        }
    }
    
    func deleteProject(_ project: Project) async {
        let context = coreDataStack.viewContext
        
        let request: NSFetchRequest<ProjectEntity> = ProjectEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", project.id as CVarArg)
        
        if let entity = try? context.fetch(request).first {
            context.delete(entity)
            appData.projects.removeAll { $0.id == project.id }
            saveContext()
        }
    }
        
    func updateUserProfile(_ profile: UserProfile) async {
        let context = coreDataStack.viewContext
        
        let request: NSFetchRequest<UserProfileEntity> = UserProfileEntity.fetchRequest()
        
        let entity: UserProfileEntity
        if let existingEntity = try? context.fetch(request).first {
            entity = existingEntity
        } else {
            entity = UserProfileEntity(context: context)
        }
        
        entity.update(from: profile)
        appData.userProfile = profile
        saveContext()
    }
}
