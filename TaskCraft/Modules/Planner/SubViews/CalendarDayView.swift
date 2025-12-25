
import SwiftUI

struct CalendarDayView: View {
    let day: CalendarDay
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text("\(day.dayNumber)")
                    .font(.system(size: 16, weight: day.isToday ? .bold : .regular))
                    .foregroundColor(foregroundColor(for: day))
                
                if day.hasTasks {
                    Circle()
                        .fill(workoutIndicatorColor(for: day))
                        .frame(width: 6, height: 6)
                } else {
                    Spacer()
                        .frame(height: 6)
                }
            }
            .frame(width: 44, height: 60)
            .background(backgroundColor(for: day))
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func foregroundColor(for day: CalendarDay) -> Color {
        if !day.isCurrentMonth {
            return .secondary.opacity(0.5)
        }
        if day.isSelected {
            return .white
        }
        if day.isToday {
            return .blue
        }
        return .primary
    }
    
    private func backgroundColor(for day: CalendarDay) -> Color {
        if day.isSelected {
            return .blue
        }
        if day.isToday {
            return .blue.opacity(0.1)
        }
        return Color(.systemGray6)
    }
    
    private func workoutIndicatorColor(for day: CalendarDay) -> Color {
        if day.isSelected {
            return .white
        }
        if day.isToday {
            return .blue
        }
        return .blue
    }
}
