import SwiftUI
import SwiftData

@Observable
final class CalendarViewModel {
    var selectedDate: Date = Date()
    var displayedMonth: Date = Date()
    var showingShiftDetail: Bool = false
    var selectedShift: Shift?

    func shiftsForDate(_ date: Date, allShifts: [Shift]) -> [Shift] {
        allShifts.filter { $0.date.isSameDay(as: date) }
    }

    func calendarGridDays(for month: Date) -> [Date?] {
        let start = month.startOfMonth
        let numberOfDays = month.numberOfDaysInMonth
        let firstWeekday = month.firstWeekdayOfMonth

        var days: [Date?] = Array(repeating: nil, count: firstWeekday - 1)
        for dayOffset in 0..<numberOfDays {
            if let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: start) {
                days.append(date)
            }
        }
        let remaining = 7 - (days.count % 7)
        if remaining < 7 {
            days.append(contentsOf: Array(repeating: nil, count: remaining))
        }
        return days
    }

    func previousMonth() {
        displayedMonth = Calendar.current.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
    }

    func nextMonth() {
        displayedMonth = Calendar.current.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
    }

    func today() {
        displayedMonth = Date()
        selectedDate = Date()
    }
}
