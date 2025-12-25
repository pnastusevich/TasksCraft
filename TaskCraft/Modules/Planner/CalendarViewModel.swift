import Foundation
import Combine
import SwiftUI

@MainActor
final class CalendarViewModel: ObservableObject {
    @Published var selectedDate: Date?
    @Published var currentMonth: Date = Date()
    @Published var calendarDays: [CalendarDay] = []
    @Published var tasksByDate: [Date: [TodoTask]] = [:]
    
    let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
    private let storageService = StorageService.shared
    private let calendar = Calendar.current
    private weak var coordinator: AppCoordinator?
    
    func setCoordinator(_ coordinator: AppCoordinator) {
        self.coordinator = coordinator
    }
    
    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonth)
    }
    
    init() {
        Task {
            await loadTasks()
            generateCalendarDays()
        }
    }
    
    func loadTasks() async {
        await storageService.loadData()
        
        var grouped: [Date: [TodoTask]] = [:]
        
        for task in storageService.appData.tasks {
            if let scheduledDate = task.scheduledDate {
                let dayStart = calendar.startOfDay(for: scheduledDate)
                grouped[dayStart, default: []].append(task)
            }
        }
        
        tasksByDate = grouped
        generateCalendarDays()
    }
    
    func generateCalendarDays() {
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!
        let firstWeekday = calendar.component(.weekday, from: startOfMonth) - 1
        
        var days: [CalendarDay] = []
        
        if firstWeekday > 0 {
            let previousMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth)!
            let daysInPreviousMonth = calendar.range(of: .day, in: .month, for: previousMonth)!.count
            
            for i in (daysInPreviousMonth - firstWeekday + 1)...daysInPreviousMonth {
                if let date = calendar.date(byAdding: .day, value: i - daysInPreviousMonth, to: startOfMonth) {
                    let dayStart = calendar.startOfDay(for: date)
                    let hasTasks = tasksByDate[dayStart] != nil && !tasksByDate[dayStart]!.isEmpty
                    
                    days.append(CalendarDay(
                        date: date,
                        dayNumber: i,
                        isCurrentMonth: false,
                        hasTasks: hasTasks
                    ))
                }
            }
        }
        
        let daysInMonth = calendar.range(of: .day, in: .month, for: currentMonth)!.count
        let today = calendar.startOfDay(for: Date())
        
        for day in 1...daysInMonth {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                let dayStart = calendar.startOfDay(for: date)
                let isToday = dayStart == today
                let isSelected = selectedDate != nil && dayStart == calendar.startOfDay(for: selectedDate!)
                let hasTasks = tasksByDate[dayStart] != nil && !tasksByDate[dayStart]!.isEmpty
                
                days.append(CalendarDay(
                    date: date,
                    dayNumber: day,
                    isToday: isToday,
                    isSelected: isSelected,
                    isCurrentMonth: true,
                    hasTasks: hasTasks
                ))
            }
        }
        
        let totalDays = days.count
        let remainingDays = 42 - totalDays
        
        if remainingDays > 0 {
            for day in 1...remainingDays {
                if let date = calendar.date(byAdding: .day, value: daysInMonth + day - 1, to: startOfMonth) {
                    let dayStart = calendar.startOfDay(for: date)
                    let hasTasks = tasksByDate[dayStart] != nil && !tasksByDate[dayStart]!.isEmpty
                    
                    days.append(CalendarDay(
                        date: date,
                        dayNumber: day,
                        isCurrentMonth: false,
                        hasTasks: hasTasks
                    ))
                }
            }
        }
        
        calendarDays = days
    }
    
    func selectDate(_ date: Date) {
        let dayStart = calendar.startOfDay(for: date)
        selectedDate = dayStart
        
        let selectedMonth = calendar.component(.month, from: dayStart)
        let selectedYear = calendar.component(.year, from: dayStart)
        let currentMonthValue = calendar.component(.month, from: currentMonth)
        let currentYearValue = calendar.component(.year, from: currentMonth)
        
        if selectedMonth != currentMonthValue || selectedYear != currentYearValue {
            if let newMonth = calendar.date(from: DateComponents(year: selectedYear, month: selectedMonth)) {
                currentMonth = newMonth
            }
        }
        
        generateCalendarDays()
    }
    
    func goToPreviousMonth() {
        if let previousMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
            currentMonth = previousMonth
            generateCalendarDays()
        }
    }
    
    func goToNextMonth() {
        if let nextMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) {
            currentMonth = nextMonth
            generateCalendarDays()
        }
    }
    
    func goToToday() {
        currentMonth = Date()
        selectDate(Date())
    }
    
    func tasks(for date: Date) -> [TodoTask] {
        let dayStart = calendar.startOfDay(for: date)
        return tasksByDate[dayStart] ?? []
    }
}

