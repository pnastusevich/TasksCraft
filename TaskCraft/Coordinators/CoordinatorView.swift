import SwiftUI

struct CoordinatorView: View {
    @StateObject private var coordinator = AppCoordinator()
    
    var body: some View {
        MainTabView()
            .sheet(item: Binding(
                get: { coordinator.presentedSheet },
                set: { _ in coordinator.dismissSheet() }
            )) { route in
                sheetView(for: route)
            }
            .fullScreenCover(item: Binding(
                get: { coordinator.presentedFullScreen },
                set: { _ in coordinator.dismissFullScreen() }
            )) { route in
                fullScreenView(for: route)
            }
            .environmentObject(coordinator)
    }
    
    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .taskDetail(let task):
            TaskDetailCoordinatorView(task: task)
        default:
            EmptyView()
        }
    }
    
    @ViewBuilder
    private func sheetView(for route: AppRoute) -> some View {
        switch route {
        case .addTask:
            AddTaskCoordinatorView()
        case .editTask(let task):
            EditTaskCoordinatorView(task: task)
        case .addProject:
            AddProjectCoordinatorView()
        case .editProject(let project):
            EditProjectCoordinatorView(project: project)
        case .pomodoroTimer(let task):
            PomodoroTimerCoordinatorView(task: task)
        default:
            EmptyView()
        }
    }
    
    @ViewBuilder
    private func fullScreenView(for route: AppRoute) -> some View {
        EmptyView()
    }
}

struct TaskDetailCoordinatorView: View {
    let task: TodoTask
    @EnvironmentObject var coordinator: AppCoordinator
    
    var body: some View {
        TaskDetailView(task: task)
    }
}

struct AddTaskCoordinatorView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @StateObject private var viewModel = TodayViewModel()
    
    var body: some View {
        TaskEditView(
            task: nil,
            onSave: { task in
                Task {
                    await viewModel.addTask(task)
                    coordinator.dismissSheet()
                }
            }
        )
    }
}

struct EditTaskCoordinatorView: View {
    let task: TodoTask
    @EnvironmentObject var coordinator: AppCoordinator
    @StateObject private var viewModel: TaskDetailViewModel
    
    init(task: TodoTask) {
        self.task = task
        _viewModel = StateObject(wrappedValue: TaskDetailViewModel(task: task))
    }
    
    var body: some View {
        TaskEditView(
            task: task,
            onSave: { updatedTask in
                Task {
                    await viewModel.updateTask(updatedTask)
                    coordinator.dismissSheet()
                }
            }
        )
    }
}

struct AddProjectCoordinatorView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @StateObject private var viewModel = ProjectsViewModel()
    
    var body: some View {
        ProjectEditView(
            project: nil,
            onSave: { project in
                Task {
                    await viewModel.addProject(project)
                    coordinator.dismissSheet()
                }
            }
        )
    }
}

struct EditProjectCoordinatorView: View {
    let project: Project
    @EnvironmentObject var coordinator: AppCoordinator
    @StateObject private var viewModel = ProjectsViewModel()
    
    var body: some View {
        ProjectEditView(
            project: project,
            onSave: { updatedProject in
                Task {
                    await viewModel.updateProject(updatedProject)
                    coordinator.dismissSheet()
                }
            }
        )
    }
}

struct PomodoroTimerCoordinatorView: View {
    let task: TodoTask
    @EnvironmentObject var coordinator: AppCoordinator
    @StateObject private var pomodoroTimer = PomodoroTimer()
    
    var body: some View {
        PomodoroTimerView(task: task, timer: pomodoroTimer)
    }
}

