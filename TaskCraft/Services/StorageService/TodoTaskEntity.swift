import Foundation
import CoreData

@objc(TodoTaskEntity)
public class TodoTaskEntity: NSManagedObject {
    
}

extension TodoTaskEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<TodoTaskEntity> {
        return NSFetchRequest<TodoTaskEntity>(entityName: "TodoTaskEntity")
    }
    
    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var notes: String?
    @NSManaged public var priority: String?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var createdAt: Date?
    @NSManaged public var dueDate: Date?
    @NSManaged public var completedAt: Date?
    @NSManaged public var projectId: UUID?
    @NSManaged public var scheduledDate: Date?
    @NSManaged public var pomodoroMinutes: Int32
    @NSManaged public var pomodoroCompleted: Int32
}

extension TodoTaskEntity : Identifiable {
    
}

