import Foundation

struct CalendarDay: Identifiable {
    let id: UUID
    let date: Date
    let dayNumber: Int
    let isToday: Bool
    let isSelected: Bool
    let isCurrentMonth: Bool
    let hasTasks: Bool
    
    init(
        id: UUID = UUID(),
        date: Date,
        dayNumber: Int,
        isToday: Bool = false,
        isSelected: Bool = false,
        isCurrentMonth: Bool = true,
        hasTasks: Bool = false
    ) {
        self.id = id
        self.date = date
        self.dayNumber = dayNumber
        self.isToday = isToday
        self.isSelected = isSelected
        self.isCurrentMonth = isCurrentMonth
        self.hasTasks = hasTasks
    }
}

