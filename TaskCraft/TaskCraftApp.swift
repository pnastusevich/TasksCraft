import SwiftUI

@main
struct TaskCraftApp: App {
    let persistenceController = CoreDataStack.shared
    
    init() {
        AppLogger.appLaunch()
        _ = persistenceController.persistentContainer
    }
    
    var body: some Scene {
        WindowGroup {
            CoordinatorView()
                .environment(\.managedObjectContext, persistenceController.viewContext)
        }
    }
}
