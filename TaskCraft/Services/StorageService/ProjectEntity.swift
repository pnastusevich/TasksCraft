import Foundation
import CoreData

@objc(ProjectEntity)
public class ProjectEntity: NSManagedObject {
    
}

extension ProjectEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ProjectEntity> {
        return NSFetchRequest<ProjectEntity>(entityName: "ProjectEntity")
    }
    
    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var color: String?
    @NSManaged public var icon: String?
    @NSManaged public var createdAt: Date?
}

extension ProjectEntity : Identifiable {
    
}

