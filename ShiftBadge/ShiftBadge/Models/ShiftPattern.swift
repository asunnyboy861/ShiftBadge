import SwiftData
import Foundation

@Model
final class ShiftPattern {
    var id: UUID = UUID()
    var name: String = ""
    var patternDaysRaw: Data = Data()
    var startDate: Date = Date()
    var createdAt: Date = Date()

    var patternDays: [PatternDay] {
        get {
            guard let decoded = try? JSONDecoder().decode([PatternDay].self, from: patternDaysRaw) else { return [] }
            return decoded
        }
        set {
            patternDaysRaw = (try? JSONEncoder().encode(newValue)) ?? Data()
        }
    }

    init(name: String, patternDays: [PatternDay], startDate: Date) {
        self.id = UUID()
        self.name = name
        self.patternDays = patternDays
        self.startDate = startDate
        self.createdAt = Date()
    }
}

struct PatternDay: Codable, Identifiable {
    var id: UUID = UUID()
    var dayIndex: Int = 0
    var shiftTypeRaw: String = ShiftType.dayShift.rawValue
    var customLabel: String = ""
    var colorHex: String = "#4A90D9"
    var startHour: Int = 7
    var startMinute: Int = 0
    var endHour: Int = 19
    var endMinute: Int = 0
    var crossesMidnight: Bool = false

    var shiftType: ShiftType {
        get { ShiftType(rawValue: shiftTypeRaw) ?? .dayShift }
        set { shiftTypeRaw = newValue.rawValue }
    }

    init(dayIndex: Int, shiftType: ShiftType = .dayShift, customLabel: String = "",
         colorHex: String = "#4A90D9", startHour: Int = 7, startMinute: Int = 0,
         endHour: Int = 19, endMinute: Int = 0, crossesMidnight: Bool = false) {
        self.id = UUID()
        self.dayIndex = dayIndex
        self.shiftTypeRaw = shiftType.rawValue
        self.customLabel = customLabel
        self.colorHex = shiftType == .dayShift ? colorHex : shiftType.defaultColorHex
        self.startHour = startHour
        self.startMinute = startMinute
        self.endHour = endHour
        self.endMinute = endMinute
        self.crossesMidnight = crossesMidnight
    }
}
