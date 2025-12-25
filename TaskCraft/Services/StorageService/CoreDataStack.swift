import Foundation
import CoreData

final class CoreDataStack {
    static let shared = CoreDataStack()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let model = NSManagedObjectModel()
        
        let todoTaskEntity = NSEntityDescription()
        todoTaskEntity.name = "TodoTaskEntity"
        todoTaskEntity.managedObjectClassName = "TodoTaskEntity"
        
        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false
        
        let titleAttr = NSAttributeDescription()
        titleAttr.name = "title"
        titleAttr.attributeType = .stringAttributeType
        titleAttr.isOptional = false
        
        let notesAttr = NSAttributeDescription()
        notesAttr.name = "notes"
        notesAttr.attributeType = .stringAttributeType
        notesAttr.isOptional = true
        
        let priorityAttr = NSAttributeDescription()
        priorityAttr.name = "priority"
        priorityAttr.attributeType = .stringAttributeType
        priorityAttr.isOptional = false
        
        let isCompletedAttr = NSAttributeDescription()
        isCompletedAttr.name = "isCompleted"
        isCompletedAttr.attributeType = .booleanAttributeType
        isCompletedAttr.isOptional = false
        
        let createdAtAttr = NSAttributeDescription()
        createdAtAttr.name = "createdAt"
        createdAtAttr.attributeType = .dateAttributeType
        createdAtAttr.isOptional = false
        
        let dueDateAttr = NSAttributeDescription()
        dueDateAttr.name = "dueDate"
        dueDateAttr.attributeType = .dateAttributeType
        dueDateAttr.isOptional = true
        
        let completedAtAttr = NSAttributeDescription()
        completedAtAttr.name = "completedAt"
        completedAtAttr.attributeType = .dateAttributeType
        completedAtAttr.isOptional = true
        
        let projectIdAttr = NSAttributeDescription()
        projectIdAttr.name = "projectId"
        projectIdAttr.attributeType = .UUIDAttributeType
        projectIdAttr.isOptional = true
        
        let scheduledDateAttr = NSAttributeDescription()
        scheduledDateAttr.name = "scheduledDate"
        scheduledDateAttr.attributeType = .dateAttributeType
        scheduledDateAttr.isOptional = true
        
        let pomodoroMinutesAttr = NSAttributeDescription()
        pomodoroMinutesAttr.name = "pomodoroMinutes"
        pomodoroMinutesAttr.attributeType = .integer32AttributeType
        pomodoroMinutesAttr.isOptional = false
        pomodoroMinutesAttr.defaultValue = 25
        
        let pomodoroCompletedAttr = NSAttributeDescription()
        pomodoroCompletedAttr.name = "pomodoroCompleted"
        pomodoroCompletedAttr.attributeType = .integer32AttributeType
        pomodoroCompletedAttr.isOptional = false
        pomodoroCompletedAttr.defaultValue = 0
        
        todoTaskEntity.properties = [idAttr, titleAttr, notesAttr, priorityAttr, isCompletedAttr, createdAtAttr, dueDateAttr, completedAtAttr, projectIdAttr, scheduledDateAttr, pomodoroMinutesAttr, pomodoroCompletedAttr]
        
        let projectEntity = NSEntityDescription()
        projectEntity.name = "ProjectEntity"
        projectEntity.managedObjectClassName = "ProjectEntity"
        
        let projectIdAttr2 = NSAttributeDescription()
        projectIdAttr2.name = "id"
        projectIdAttr2.attributeType = .UUIDAttributeType
        projectIdAttr2.isOptional = false
        
        let nameAttr = NSAttributeDescription()
        nameAttr.name = "name"
        nameAttr.attributeType = .stringAttributeType
        nameAttr.isOptional = false
        
        let colorAttr = NSAttributeDescription()
        colorAttr.name = "color"
        colorAttr.attributeType = .stringAttributeType
        colorAttr.isOptional = false
        
        let iconAttr = NSAttributeDescription()
        iconAttr.name = "icon"
        iconAttr.attributeType = .stringAttributeType
        iconAttr.isOptional = false
        
        let projectCreatedAtAttr = NSAttributeDescription()
        projectCreatedAtAttr.name = "createdAt"
        projectCreatedAtAttr.attributeType = .dateAttributeType
        projectCreatedAtAttr.isOptional = false
        
        projectEntity.properties = [projectIdAttr2, nameAttr, colorAttr, iconAttr, projectCreatedAtAttr]
        
        let userProfileEntity = NSEntityDescription()
        userProfileEntity.name = "UserProfileEntity"
        userProfileEntity.managedObjectClassName = "UserProfileEntity"
        
        let levelAttr = NSAttributeDescription()
        levelAttr.name = "level"
        levelAttr.attributeType = .integer32AttributeType
        levelAttr.isOptional = false
        levelAttr.defaultValue = 1
        
        let xpAttr = NSAttributeDescription()
        xpAttr.name = "xp"
        xpAttr.attributeType = .integer32AttributeType
        xpAttr.isOptional = false
        xpAttr.defaultValue = 0
        
        let totalTasksCompletedAttr = NSAttributeDescription()
        totalTasksCompletedAttr.name = "totalTasksCompleted"
        totalTasksCompletedAttr.attributeType = .integer32AttributeType
        totalTasksCompletedAttr.isOptional = false
        totalTasksCompletedAttr.defaultValue = 0
        
        let currentStreakAttr = NSAttributeDescription()
        currentStreakAttr.name = "currentStreak"
        currentStreakAttr.attributeType = .integer32AttributeType
        currentStreakAttr.isOptional = false
        currentStreakAttr.defaultValue = 0
        
        let longestStreakAttr = NSAttributeDescription()
        longestStreakAttr.name = "longestStreak"
        longestStreakAttr.attributeType = .integer32AttributeType
        longestStreakAttr.isOptional = false
        longestStreakAttr.defaultValue = 0
        
        let lastActivityDateAttr = NSAttributeDescription()
        lastActivityDateAttr.name = "lastActivityDate"
        lastActivityDateAttr.attributeType = .dateAttributeType
        lastActivityDateAttr.isOptional = true
        
        let totalFocusMinutesAttr = NSAttributeDescription()
        totalFocusMinutesAttr.name = "totalFocusMinutes"
        totalFocusMinutesAttr.attributeType = .integer32AttributeType
        totalFocusMinutesAttr.isOptional = false
        totalFocusMinutesAttr.defaultValue = 0
        
        let unlockedAchievementsAttr = NSAttributeDescription()
        unlockedAchievementsAttr.name = "unlockedAchievements"
        unlockedAchievementsAttr.attributeType = .transformableAttributeType
        unlockedAchievementsAttr.isOptional = true
        unlockedAchievementsAttr.valueTransformerName = NSValueTransformerName.secureUnarchiveFromDataTransformerName.rawValue
        
        let themeAttr = NSAttributeDescription()
        themeAttr.name = "theme"
        themeAttr.attributeType = .stringAttributeType
        themeAttr.isOptional = false
        
        let focusModeEnabledAttr = NSAttributeDescription()
        focusModeEnabledAttr.name = "focusModeEnabled"
        focusModeEnabledAttr.attributeType = .booleanAttributeType
        focusModeEnabledAttr.isOptional = false
        
        userProfileEntity.properties = [levelAttr, xpAttr, totalTasksCompletedAttr, currentStreakAttr, longestStreakAttr, lastActivityDateAttr, totalFocusMinutesAttr, unlockedAchievementsAttr, themeAttr, focusModeEnabledAttr]
        
        model.entities = [todoTaskEntity, projectEntity, userProfileEntity]
        
        let container = NSPersistentContainer(name: "TaskCraft", managedObjectModel: model)
        
        container.loadPersistentStores { description, error in
            if let error = error {
                AppLogger.error("CoreData failed to load: \(error.localizedDescription)", category: .storage)
                fatalError("CoreData store failed to load: \(error)")
            }
            
            AppLogger.info("CoreData store loaded successfully", category: .storage)
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        return container
    }()
    
    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    func saveContext() {
        let context = persistentContainer.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
                AppLogger.info("CoreData context saved successfully", category: .storage)
            } catch {
                AppLogger.error("CoreData failed to save: \(error.localizedDescription)", category: .storage)
            }
        }
    }
    
    func performBackgroundTask<T>(_ block: @escaping (NSManagedObjectContext) throws -> T) async throws -> T {
        try await persistentContainer.performBackgroundTask { context in
            context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
            return try block(context)
        }
    }
    
    private init() {}
}

