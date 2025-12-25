import Foundation

struct AppData: Codable {
    var tasks: [TodoTask]
    var projects: [Project]
    var userProfile: UserProfile
    
    init(
        tasks: [TodoTask] = [],
        projects: [Project] = [],
        userProfile: UserProfile = UserProfile()
    ) {
        self.tasks = tasks
        self.projects = projects
        self.userProfile = userProfile
    }
}


