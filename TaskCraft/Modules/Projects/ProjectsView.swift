import SwiftUI

struct ProjectsView: View {
    @StateObject private var viewModel = ProjectsViewModel()
    @EnvironmentObject private var coordinator: AppCoordinator
    
    var body: some View {
        NavigationStack(path: coordinator.navigationPath(for: .projects)) {
            Group {
                if viewModel.projects.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "folder")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("No projects yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Create a project to organize your tasks")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Button {
                            coordinator.presentSheet(.addProject)
                        } label: {
                            Label("Create Project", systemImage: "plus")
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(viewModel.projects) { project in
                            ProjectSectionView(
                                project: project,
                                tasks: viewModel.tasksForProject(project),
                                completionPercentage: viewModel.projectCompletionPercentage(project),
                                isCollapsed: viewModel.collapsedProjects.contains(project.id),
                                onToggleCollapse: {
                                    viewModel.toggleCollapse(project.id)
                                },
                                onEdit: {
                                    coordinator.presentSheet(.editProject(project))
                                },
                                onDelete: {
                                    Task {
                                        await viewModel.deleteProject(project)
                                    }
                                }
                            )
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Projects")
            .navigationDestination(for: AppRoute.self) { route in
                destinationView(for: route)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        coordinator.presentSheet(.addProject)
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .task {
                await viewModel.loadData()
            }
            .onReceive(NotificationCenter.default.publisher(for: .init("TaskDataChanged"))) { _ in
                Task {
                    await viewModel.loadData()
                }
            }
        }
    }
    
    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .taskDetail(let task):
            TaskDetailView(task: task)
        default:
            EmptyView()
        }
    }
}
