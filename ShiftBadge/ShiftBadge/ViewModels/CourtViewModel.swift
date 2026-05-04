import SwiftUI
import SwiftData

@Observable
final class CourtViewModel {
    var showingEntry: Bool = false
    var editingAppearance: CourtAppearance?

    func newAppearance() {
        editingAppearance = nil
        showingEntry = true
    }

    func editAppearance(_ appearance: CourtAppearance) {
        editingAppearance = appearance
        showingEntry = true
    }

    func upcomingAppearances(appearances: [CourtAppearance]) -> [CourtAppearance] {
        appearances
            .filter { $0.date >= Date().startOfDay }
            .sorted { $0.date < $1.date }
    }

    func pastAppearances(appearances: [CourtAppearance]) -> [CourtAppearance] {
        appearances
            .filter { $0.date < Date().startOfDay }
            .sorted { $0.date > $1.date }
    }

    func checkConflicts(appearances: [CourtAppearance], shifts: [Shift]) -> [CourtAppearance] {
        var conflicted: [CourtAppearance] = []
        for appearance in appearances {
            let hasShift = shifts.contains { shift in
                shift.date.isSameDay(as: appearance.date) && shift.shiftType.isWorkDay
            }
            if hasShift {
                conflicted.append(appearance)
            }
        }
        return conflicted
    }

    func deleteAppearance(_ appearance: CourtAppearance, modelContext: ModelContext) {
        modelContext.delete(appearance)
    }
}
