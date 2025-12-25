import Foundation
import OSLog

enum LogCategory: String {
    case app = "App"
    case task = "Task"
    case timer = "Timer"
    case storage = "Storage"
    case gamification = "Gamification"
}

struct AppLogger {
    private static let logger = Logger(subsystem: "com.taskcraft", category: "TaskCraft")
    
    static func log(_ message: String, category: LogCategory = .app, level: OSLogType = .info) {
        logger.log(level: level, "[\(category.rawValue)] \(message)")
    }
    
    static func info(_ message: String, category: LogCategory = .app) {
        log(message, category: category, level: .info)
    }
    
    static func debug(_ message: String, category: LogCategory = .app) {
        log(message, category: category, level: .debug)
    }
    
    static func error(_ message: String, category: LogCategory = .app) {
        log(message, category: category, level: .error)
    }
    
    static func appLaunch() {
        info("Application launched", category: .app)
    }
    
    static func taskCreated(taskId: UUID) {
        info("Task created with ID: \(taskId.uuidString)", category: .task)
    }
    
    static func taskCompleted(taskId: UUID) {
        info("Task completed with ID: \(taskId.uuidString)", category: .task)
    }
    
    static func taskDeleted(taskId: UUID) {
        info("Task deleted with ID: \(taskId.uuidString)", category: .task)
    }
    
    static func timerStarted(taskId: UUID, duration: Int) {
        info("Timer started for task ID: \(taskId.uuidString), duration: \(duration) minutes", category: .timer)
    }
    
    static func timerStopped(taskId: UUID, completed: Bool) {
        info("Timer stopped for task ID: \(taskId.uuidString), completed: \(completed)", category: .timer)
    }
}


