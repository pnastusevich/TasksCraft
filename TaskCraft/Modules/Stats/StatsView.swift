import SwiftUI
import Charts

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        StatCardView(
                            title: "Tasks Completed",
                            value: "\(viewModel.stats.totalTasksCompleted)",
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                        
                        StatCardView(
                            title: "Current Streak",
                            value: "\(viewModel.stats.currentStreak) days",
                            icon: "flame.fill",
                            color: .orange
                        )
                        
                        StatCardView(
                            title: "Longest Streak",
                            value: "\(viewModel.stats.longestStreak) days",
                            icon: "calendar",
                            color: .blue
                        )
                        
                        StatCardView(
                            title: "Focus Time",
                            value: "\(viewModel.stats.totalFocusMinutes) min",
                            icon: "timer",
                            color: .purple
                        )
                    }
                    .padding(.horizontal)
                    
                    if !viewModel.stats.tasksByDay.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tasks Completed Over Time")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            Chart {
                                ForEach(sortedTaskDays, id: \.date) { item in
                                    BarMark(
                                        x: .value("Date", item.date, unit: .day),
                                        y: .value("Tasks", item.count)
                                    )
                                    .foregroundStyle(Color.blue.gradient)
                                }
                            }
                            .frame(height: 200)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.systemBackground))
                            )
                            .padding(.horizontal)
                        }
                    }
                    
                    if let mostProductive = viewModel.mostProductiveWeekday {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Most Productive Day")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            HStack {
                                Spacer()
                                VStack(spacing: 8) {
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(.yellow)
                                    Text(mostProductive)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                    Text("Most tasks completed")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.systemBackground))
                            )
                            .padding(.horizontal)
                        }
                    }
                    
                    if !viewModel.stats.tasksByWeekday.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tasks by Day of Week")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            Chart {
                                ForEach(weekdayData, id: \.weekday) { item in
                                    BarMark(
                                        x: .value("Day", item.name),
                                        y: .value("Tasks", item.count)
                                    )
                                    .foregroundStyle(Color.orange.gradient)
                                }
                            }
                            .frame(height: 200)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.systemBackground))
                            )
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Statistics")
            .task {
                await viewModel.loadStats()
            }
        }
    }
    
    private var sortedTaskDays: [(date: Date, count: Int)] {
        viewModel.stats.tasksByDay
            .map { (date: $0.key, count: $0.value) }
            .sorted { $0.date < $1.date }
    }
    
    private var weekdayData: [(weekday: Int, name: String, count: Int)] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let weekdayNames = formatter.shortWeekdaySymbols ?? []
        
        return (1...7).map { weekday in
            let name = weekdayNames[weekday - 1]
            let count = viewModel.stats.tasksByWeekday[weekday] ?? 0
            return (weekday: weekday, name: name, count: count)
        }
    }
}





