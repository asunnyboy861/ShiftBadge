import SwiftUI
import SwiftData

@Observable
final class PatternViewModel {
    var name: String = ""
    var patternDays: [PatternDay] = []
    var startDate: Date = Date()
    var showingEditor: Bool = false
    var editingPattern: ShiftPattern?

    func newPattern() {
        name = ""
        patternDays = [
            PatternDay(dayIndex: 0, shiftType: .dayShift),
            PatternDay(dayIndex: 1, shiftType: .dayShift),
            PatternDay(dayIndex: 2, shiftType: .dayShift),
            PatternDay(dayIndex: 3, shiftType: .dayShift),
            PatternDay(dayIndex: 4, shiftType: .dayShift),
            PatternDay(dayIndex: 5, shiftType: .dayOff),
            PatternDay(dayIndex: 6, shiftType: .dayOff)
        ]
        startDate = Date()
        editingPattern = nil
        showingEditor = true
    }

    func editPattern(_ pattern: ShiftPattern) {
        name = pattern.name
        patternDays = pattern.patternDays
        startDate = pattern.startDate
        editingPattern = pattern
        showingEditor = true
    }

    func addDay() {
        patternDays.append(PatternDay(dayIndex: patternDays.count, shiftType: .dayOff))
    }

    func removeDay(at index: Int) {
        guard patternDays.count > 1 else { return }
        patternDays.remove(at: index)
        for i in 0..<patternDays.count {
            patternDays[i].dayIndex = i
        }
    }

    func savePattern(modelContext: ModelContext) {
        if let existing = editingPattern {
            existing.name = name
            existing.patternDays = patternDays
            existing.startDate = startDate
        } else {
            let pattern = ShiftPattern(name: name, patternDays: patternDays, startDate: startDate)
            modelContext.insert(pattern)
        }
        showingEditor = false
    }

    func applyPattern(_ pattern: ShiftPattern, modelContext: ModelContext) {
        let shifts = ShiftPatternEngine.generateShifts(
            pattern: pattern,
            from: pattern.startDate,
            to: Date().adding(days: 365)
        )
        for shift in shifts {
            modelContext.insert(shift)
        }
    }

    func deletePattern(_ pattern: ShiftPattern, modelContext: ModelContext) {
        modelContext.delete(pattern)
    }
}
