import Foundation

struct ShiftPatternEngine {
    static func generateShifts(pattern: ShiftPattern, from startDate: Date, to endDate: Date) -> [Shift] {
        var shifts: [Shift] = []
        let patternDays = pattern.patternDays
        let patternLength = patternDays.count
        guard patternLength > 0 else { return shifts }

        let calendar = Calendar.current
        var currentDate = startDate.startOfDay

        while currentDate <= endDate.startOfDay {
            let daysSinceStart = calendar.dateComponents([.day], from: pattern.startDate.startOfDay, to: currentDate).day ?? 0
            let patternIndex = ((daysSinceStart % patternLength) + patternLength) % patternLength
            let patternDay = patternDays[patternIndex]

            if patternDay.shiftType != .dayOff {
                let shift = Shift(
                    date: currentDate,
                    shiftType: patternDay.shiftType,
                    customLabel: patternDay.customLabel,
                    colorHex: patternDay.colorHex,
                    startHour: patternDay.startHour,
                    startMinute: patternDay.startMinute,
                    endHour: patternDay.endHour,
                    endMinute: patternDay.endMinute,
                    crossesMidnight: patternDay.crossesMidnight
                )
                shift.patternName = pattern.name
                shifts.append(shift)
            }

            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDate
        }

        return shifts
    }
}
