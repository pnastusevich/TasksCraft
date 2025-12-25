import Foundation
import CoreData

@objc(UserProfileEntity)
public class UserProfileEntity: NSManagedObject {
    
}

extension UserProfileEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserProfileEntity> {
        return NSFetchRequest<UserProfileEntity>(entityName: "UserProfileEntity")
    }
    
    @NSManaged public var level: Int32
    @NSManaged public var xp: Int32
    @NSManaged public var totalTasksCompleted: Int32
    @NSManaged public var currentStreak: Int32
    @NSManaged public var longestStreak: Int32
    @NSManaged public var lastActivityDate: Date?
    @NSManaged public var totalFocusMinutes: Int32
    @NSManaged public var unlockedAchievements: Set<String>?
    @NSManaged public var theme: String?
    @NSManaged public var focusModeEnabled: Bool
}

extension UserProfileEntity : Identifiable {
    
}

