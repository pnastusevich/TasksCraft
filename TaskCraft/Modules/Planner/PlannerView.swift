import SwiftUI

struct PlannerView: View {
    @StateObject private var viewModel = CalendarViewModel()
    @EnvironmentObject private var coordinator: AppCoordinator
    
    var body: some View {
        NavigationStack(path: coordinator.navigationPath(for: .planner)) {
            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: 0) {
                        HStack {
                            Button(action: { viewModel.goToPreviousMonth() }) {
                                Image(systemName: "chevron.left")
                                    .font(.title3)
                                    .foregroundColor(.primary)
                            }
                            
                            Spacer()
                            
                            VStack {
                                Text(viewModel.monthYearString)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                
                                Button("Today") {
                                    viewModel.goToToday()
                                }
                                .font(.caption)
                                .foregroundColor(.blue)
                            }
                            
                            Spacer()
                            
                            Button(action: { viewModel.goToNextMonth() }) {
                                Image(systemName: "chevron.right")
                                    .font(.title3)
                                    .foregroundColor(.primary)
                            }
                        }
                        .padding()
                        
                        HStack(spacing: 0) {
                            ForEach(viewModel.weekdays, id: \.self) { weekday in
                                Text(weekday)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                            ForEach(viewModel.calendarDays) { day in
                                CalendarDayView(day: day) {
                                    viewModel.selectDate(day.date)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    Divider()
                        .padding(.vertical)
                    
                    if let selectedDate = viewModel.selectedDate {
                        TaskListView(
                            date: selectedDate,
                            tasks: viewModel.tasks(for: selectedDate)
                        )
                    } else {
                        Text("Select a day to view tasks")
                            .foregroundColor(.secondary)
                            .padding()
                    }
                }
            }
            .navigationTitle("Planner")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: AppRoute.self) { route in
                destinationView(for: route)
            }
            .task {
                await viewModel.loadTasks()
            }
            .onReceive(NotificationCenter.default.publisher(for: .init("TaskDataChanged"))) { _ in
                Task {
                    await viewModel.loadTasks()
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

