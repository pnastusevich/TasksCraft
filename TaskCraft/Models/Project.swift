import Foundation

struct Project: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var color: String
    var icon: String
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        color: String = "blue",
        icon: String = "folder",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.color = color
        self.icon = icon
        self.createdAt = createdAt
    }
    
    static let availableColors = ["blue", "green", "orange", "purple", "pink", "red", "yellow", "indigo"]
    static let availableIcons = ["folder", "briefcase", "heart", "star", "flag", "book", "gamecontroller", "paintbrush"]
}


