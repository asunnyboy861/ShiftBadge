import SwiftUI
import SwiftData

@Observable
final class TimeOffViewModel {
    var showingEntry: Bool = false
    var editingBalance: TimeOffBalance?

    func newBalance() {
        editingBalance = nil
        showingEntry = true
    }

    func editBalance(_ balance: TimeOffBalance) {
        editingBalance = balance
        showingEntry = true
    }

    func totalVacationRemaining(balances: [TimeOffBalance]) -> Double {
        balances.filter { $0.category == .vacation }.reduce(0) { $0 + $1.remaining }
    }

    func totalSickRemaining(balances: [TimeOffBalance]) -> Double {
        balances.filter { $0.category == .sick }.reduce(0) { $0 + $1.remaining }
    }

    func deleteBalance(_ balance: TimeOffBalance, modelContext: ModelContext) {
        modelContext.delete(balance)
    }
}
