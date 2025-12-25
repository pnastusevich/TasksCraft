import SwiftUI

struct TodayView: View {
    @StateObject private var viewModel = TodayViewModel()
    @EnvironmentObject private var coordinator: AppCoordinator
    
    var body: some View {
        NavigationStack(path: coordinator.navigationPath(for: .today)) {
            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(viewModel.completedCount) of \(viewModel.totalCount) completed")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    ProgressView(value: viewModel.todayProgress)
                        .progressViewStyle(.linear)
                        .padding(.horizontal)
                }
                .padding(.vertical)
                .background(Color(.systemGroupedBackground))
                
                if viewModel.tasks.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "checklist")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("No tasks for today")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Add a task to get started")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(viewModel.tasks) { task in
                            Button {
                                coordinator.navigate(to: .taskDetail(task), in: .today)
                            } label: {
                                TaskRowView(
                                    task: task,
                                    onComplete: {
                                        viewModel.handleCompleteTask(task)
                                    },
                                    onMoveToTomorrow: {
                                        viewModel.handleMoveToTomorrow(task)
                                    },
                                    onStartTimer: {
                                        coordinator.presentSheet(.pomodoroTimer(task))
                                    }
                                )
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    viewModel.handleCompleteTask(task)
                                } label: {
                                    Label("Complete", systemImage: "checkmark")
                                }
                                .tint(.green)
                                
                                Button {
                                    viewModel.handleMoveToTomorrow(task)
                                } label: {
                                    Label("Tomorrow", systemImage: "arrow.right")
                                }
                                .tint(.orange)
                            }
                        }
                        .onDelete { indexSet in
                            viewModel.handleDeleteTasks(at: indexSet)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Today")
            .navigationDestination(for: AppRoute.self) { route in
                destinationView(for: route)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        coordinator.presentSheet(.addTask)
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .task {
                await viewModel.loadTodayTasks()
            }
            .onReceive(NotificationCenter.default.publisher(for: .init("TaskDataChanged"))) { _ in
                Task {
                    await viewModel.loadTodayTasks()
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
    


