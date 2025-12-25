import SwiftUI
import Combine

enum AppRoute: Hashable, Identifiable {
    case taskDetail(TodoTask)
    case addTask
    case editTask(TodoTask)
    case addProject
    case editProject(Project)
    case pomodoroTimer(TodoTask)
    
    var id: Self { self }
    
    static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        switch (lhs, rhs) {
        case (.taskDetail(let lhsTask), .taskDetail(let rhsTask)):
            return lhsTask.id == rhsTask.id
        case (.editTask(let lhsTask), .editTask(let rhsTask)):
            return lhsTask.id == rhsTask.id
        case (.editProject(let lhsProject), .editProject(let rhsProject)):
            return lhsProject.id == rhsProject.id
        case (.pomodoroTimer(let lhsTask), .pomodoroTimer(let rhsTask)):
            return lhsTask.id == rhsTask.id
        case (.addTask, .addTask), (.addProject, .addProject):
            return true
        default:
            return false
        }
    }
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case .taskDetail(let task):
            hasher.combine("taskDetail")
            hasher.combine(task.id)
        case .editTask(let task):
            hasher.combine("editTask")
            hasher.combine(task.id)
        case .editProject(let project):
            hasher.combine("editProject")
            hasher.combine(project.id)
        case .pomodoroTimer(let task):
            hasher.combine("pomodoroTimer")
            hasher.combine(task.id)
        case .addTask:
            hasher.combine("addTask")
        case .addProject:
            hasher.combine("addProject")
        }
    }
}

protocol CoordinatorProtocol: ObservableObject {
    var path: NavigationPath { get set }
    var presentedSheet: AppRoute? { get set }
    var presentedFullScreen: AppRoute? { get set }
    
    func navigate(to route: AppRoute)
    func presentSheet(_ route: AppRoute)
    func presentFullScreen(_ route: AppRoute)
    func dismissSheet()
    func dismissFullScreen()
    func pop()
    func popToRoot()
}

enum TabType {
    case today
    case projects
    case planner
    case stats
    case profile
}

@MainActor
class AppCoordinator: CoordinatorProtocol {
    @Published var path = NavigationPath()
    @Published var todayPath = NavigationPath()
    @Published var projectsPath = NavigationPath()
    @Published var plannerPath = NavigationPath()
    @Published var statsPath = NavigationPath()
    @Published var profilePath = NavigationPath()
    @Published var presentedSheet: AppRoute? = nil
    @Published var presentedFullScreen: AppRoute? = nil
    
    func navigationPath(for tab: TabType) -> Binding<NavigationPath> {
        switch tab {
        case .today:
            return Binding(
                get: { self.todayPath },
                set: { self.todayPath = $0 }
            )
        case .projects:
            return Binding(
                get: { self.projectsPath },
                set: { self.projectsPath = $0 }
            )
        case .planner:
            return Binding(
                get: { self.plannerPath },
                set: { self.plannerPath = $0 }
            )
        case .stats:
            return Binding(
                get: { self.statsPath },
                set: { self.statsPath = $0 }
            )
        case .profile:
            return Binding(
                get: { self.profilePath },
                set: { self.profilePath = $0 }
            )
        }
    }
    
    func navigate(to route: AppRoute, in tab: TabType) {
        let pathBinding = navigationPath(for: tab)
        pathBinding.wrappedValue.append(route)
        AppLogger.debug("Navigated to route: \(route) in tab: \(tab)")
    }
    
    func navigate(to route: AppRoute) {
        path.append(route)
        AppLogger.debug("Navigated to route: \(route)")
    }
    
    func presentSheet(_ route: AppRoute) {
        presentedSheet = route
        AppLogger.debug("Presented sheet: \(route)")
    }
    
    func presentFullScreen(_ route: AppRoute) {
        presentedFullScreen = route
        AppLogger.debug("Presented full screen: \(route)")
    }
    
    func dismissSheet() {
        AppLogger.debug("Dismissed sheet")
        presentedSheet = nil
    }
    
    func dismissFullScreen() {
        AppLogger.debug("Dismissed full screen")
        presentedFullScreen = nil
    }
    
    func pop() {
        if !path.isEmpty {
            path.removeLast()
            AppLogger.debug("Popped navigation")
        }
    }
    
    func popToRoot() {
        path.removeLast(path.count)
        AppLogger.debug("Popped to root")
    }
}


