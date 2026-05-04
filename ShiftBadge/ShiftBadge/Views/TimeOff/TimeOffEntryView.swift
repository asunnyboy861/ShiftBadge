import SwiftUI
import SwiftData

struct TimeOffEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State var viewModel: TimeOffViewModel

    @State private var category: TimeOffCategory = .vacation
    @State private var totalAllowed: Double = 120
    @State private var used: Double = 0
    @State private var carryover: Double = 0
    @State private var periodStart: Date = Date()
    @State private var periodEnd: Date = Date().addingTimeInterval(365 * 86400)

    var body: some View {
        NavigationStack {
            Form {
                Section("Category") {
                    Picker("Type", selection: $category) {
                        ForEach(TimeOffCategory.allCases) { cat in
                            HStack {
                                Image(systemName: cat.systemIconName)
                                Text(cat.rawValue)
                            }
                            .tag(cat)
                        }
                    }
                }

                Section("Balance") {
                    HStack {
                        Text("Total Allowed (hrs)")
                        Spacer()
                        TextField("", value: $totalAllowed, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    HStack {
                        Text("Used (hrs)")
                        Spacer()
                        TextField("", value: $used, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    HStack {
                        Text("Carryover (hrs)")
                        Spacer()
                        TextField("", value: $carryover, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }

                Section("Period") {
                    DatePicker("Start", selection: $periodStart, displayedComponents: .date)
                    DatePicker("End", selection: $periodEnd, displayedComponents: .date)
                }
            }
            .navigationTitle(viewModel.editingBalance == nil ? "Add Balance" : "Edit Balance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveBalance()
                        dismiss()
                    }
                    .disabled(totalAllowed <= 0)
                }
            }
            .onAppear {
                if let balance = viewModel.editingBalance {
                    category = balance.category
                    totalAllowed = balance.totalAllowed
                    used = balance.used
                    carryover = balance.carryover
                    periodStart = balance.periodStart
                    periodEnd = balance.periodEnd
                }
            }
        }
    }

    private func saveBalance() {
        if let balance = viewModel.editingBalance {
            balance.categoryRaw = category.rawValue
            balance.totalAllowed = totalAllowed
            balance.used = used
            balance.carryover = carryover
            balance.periodStart = periodStart
            balance.periodEnd = periodEnd
        } else {
            let balance = TimeOffBalance(
                category: category,
                totalAllowed: totalAllowed,
                used: used,
                carryover: carryover,
                periodStart: periodStart,
                periodEnd: periodEnd
            )
            modelContext.insert(balance)
        }
    }
}
