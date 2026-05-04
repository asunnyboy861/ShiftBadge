import SwiftData
import Foundation

@Model
final class Shift {
    var id: UUID = UUID()
    var date: Date = Date()
    var shiftTypeRaw: String = ShiftType.dayShift.rawValue
    var customLabel: String = ""
    var colorHex: String = "#4A90D9"
    var startHour: Int = 7
    var startMinute: Int = 0
    var endHour: Int = 19
    var endMinute: Int = 0
    var crossesMidnight: Bool = false
    var notes: String = ""
    var isOvertime: Bool = false
    var hoursWorked: Double = 12.0
    var patternName: String = ""

    var shiftType: ShiftType {
        get { ShiftType(rawValue: shiftTypeRaw) ?? .dayShift }
        set { shiftTypeRaw = newValue.rawValue }
    }

    var startTime: DateComponents {
        DateComponents(hour: startHour, minute: startMinute)
    }

    var endTime: DateComponents {
        DateComponents(hour: endHour, minute: endMinute)
    }

    init(date: Date, shiftType: ShiftType = .dayShift, customLabel: String = "",
         colorHex: String = "#4A90D9", startHour: Int = 7, startMinute: Int = 0,
         endHour: Int = 19, endMinute: Int = 0, crossesMidnight: Bool = false) {
        self.id = UUID()
        self.date = date
        self.shiftTypeRaw = shiftType.rawValue
        self.customLabel = customLabel
        self.colorHex = shiftType == .dayShift ? colorHex : shiftType.defaultColorHex
        self.startHour = startHour
        self.startMinute = startMinute
        self.endHour = endHour
        self.endMinute = endMinute
        self.crossesMidnight = crossesMidnight
        self.notes = ""
        self.isOvertime = false
        self.hoursWorked = crossesMidnight
            ? Double(24 - startHour + endHour) + Double(-startMinute + endMinute) / 60.0
            : Double(endHour - startHour) + Double(endMinute - startMinute) / 60.0
        self.patternName = ""
    }
}
