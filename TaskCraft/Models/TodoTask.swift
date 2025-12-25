import Foundation

struct TodoTask: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var title: String
    var notes: String
    var priority: Priority
    var isCompleted: Bool
    var createdAt: Date
    var dueDate: Date?
    var completedAt: Date?
    var projectId: UUID?
    var scheduledDate: Date?
    var pomodoroMinutes: Int
    var pomodoroCompleted: Int
    
    enum Priority: String, Codable, CaseIterable {
        case low = "low"
        case medium = "medium"
        case high = "high"
        
        var displayName: String {
            switch self {
            case .low: return "Low"
            case .medium: return "Medium"
            case .high: return "High"
            }
        }
        
        var color: String {
            switch self {
            case .low: return "blue"
            case .medium: return "orange"
            case .high: return "red"
            }
        }
    }
    
    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        priority: Priority = .medium,
        isCompleted: Bool = false,
        createdAt: Date = Date(),
        dueDate: Date? = nil,
        completedAt: Date? = nil,
        projectId: UUID? = nil,
        scheduledDate: Date? = nil,
        pomodoroMinutes: Int = 25,
        pomodoroCompleted: Int = 0
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.priority = priority
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.completedAt = completedAt
        self.projectId = projectId
        self.scheduledDate = scheduledDate
        self.pomodoroMinutes = pomodoroMinutes
        self.pomodoroCompleted = pomodoroCompleted
    }
    
    var isOverdue: Bool {
        guard let dueDate = dueDate, !isCompleted else { return false }
        return dueDate < Date()
    }
    
    var isToday: Bool {
        guard let scheduledDate = scheduledDate else { return false }
        return Calendar.current.isDateInToday(scheduledDate)
    }
}


