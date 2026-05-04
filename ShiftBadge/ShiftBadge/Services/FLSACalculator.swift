import Foundation

struct FLSACalculator {
    static let standard7kThreshold: Double = 171

    static func calculateHoursWorkedInPeriod(
        shifts: [Shift],
        periodStart: Date,
        periodEnd: Date
    ) -> Double {
        shifts
            .filter { $0.date >= periodStart.startOfDay && $0.date <= periodEnd.endOfDay }
            .filter { $0.shiftType.isWorkDay }
            .reduce(0) { $0 + $1.hoursWorked }
    }

    static func calculateOvertimeHours(
        totalHours: Double,
        threshold: Double = standard7kThreshold
    ) -> Double {
        max(0, totalHours - threshold)
    }

    static func isApproachingThreshold(
        totalHours: Double,
        threshold: Double = standard7kThreshold,
        warningPercent: Double = 0.9
    ) -> Bool {
        totalHours >= threshold * warningPercent
    }

    static func hoursUntilThreshold(
        totalHours: Double,
        threshold: Double = standard7kThreshold
    ) -> Double {
        max(0, threshold - totalHours)
    }

    static func default7kPeriod(for date: Date) -> (start: Date, end: Date) {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: date)
        let start = calendar.date(from: components) ?? date
        let end = calendar.date(byAdding: .day, value: 28, to: start) ?? date
        return (start, end)
    }
}
