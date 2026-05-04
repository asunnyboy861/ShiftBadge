import SwiftUI
import SwiftData

@Observable
final class OvertimeViewModel {
    var showingEntry: Bool = false
    var editingRecord: OvertimeRecord?
    var selectedPeriod: Date = Date()

    func newRecord() {
        editingRecord = nil
        showingEntry = true
    }

    func editRecord(_ record: OvertimeRecord) {
        editingRecord = record
        showingEntry = true
    }

    func totalOvertimeHours(records: [OvertimeRecord]) -> Double {
        records.reduce(0) { $0 + $1.hours }
    }

    func flsa7kHours(records: [OvertimeRecord]) -> Double {
        records.filter { $0.isFLSA7k }.reduce(0) { $0 + $1.hours }
    }

    func regularOvertimeHours(records: [OvertimeRecord]) -> Double {
        records.filter { !$0.isFLSA7k }.reduce(0) { $0 + $1.hours }
    }

    func recordsForMonth(_ date: Date, records: [OvertimeRecord]) -> [OvertimeRecord] {
        let start = date.startOfMonth
        let end = date.endOfMonth
        return records.filter { $0.date >= start && $0.date <= end }
    }

    func deleteRecord(_ record: OvertimeRecord, modelContext: ModelContext) {
        modelContext.delete(record)
    }
}
