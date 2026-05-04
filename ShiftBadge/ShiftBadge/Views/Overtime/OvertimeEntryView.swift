import SwiftUI
import SwiftData

struct OvertimeEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State var viewModel: OvertimeViewModel

    @State private var date: Date = Date()
    @State private var hours: Double = 4.0
    @State private var rate: Double = 1.5
    @State private var isFLSA7k: Bool = false
    @State private var flsaPeriodStart: Date = Date()
    @State private var flsaPeriodEnd: Date = Date()
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Overtime Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)

                    HStack {
                        Text("Hours")
                        Spacer()
                        TextField("", value: $hours, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }

                    HStack {
                        Text("Rate")
                        Spacer()
                        Picker("", selection: $rate) {
                            Text("1.0x").tag(1.0)
                            Text("1.5x").tag(1.5)
                            Text("2.0x").tag(2.0)
                        }
                        .pickerStyle(.menu)
                    }
                }

                Section("FLSA 7(k)") {
                    Toggle("FLSA 7(k) Exempt", isOn: $isFLSA7k)

                    if isFLSA7k {
                        DatePicker("Period Start", selection: $flsaPeriodStart, displayedComponents: .date)
                        DatePicker("Period End", selection: $flsaPeriodEnd, displayedComponents: .date)
                    }
                }

                Section("Notes") {
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(viewModel.editingRecord == nil ? "Log Overtime" : "Edit Overtime")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveRecord()
                        dismiss()
                    }
                    .disabled(hours <= 0)
                }
            }
            .onAppear {
                if let record = viewModel.editingRecord {
                    date = record.date
                    hours = record.hours
                    rate = record.rate
                    isFLSA7k = record.isFLSA7k
                    flsaPeriodStart = record.flsaPeriodStart
                    flsaPeriodEnd = record.flsaPeriodEnd
                    notes = record.notes
                } else {
                    let period = FLSACalculator.default7kPeriod(for: Date())
                    flsaPeriodStart = period.start
                    flsaPeriodEnd = period.end
                }
            }
        }
    }

    private func saveRecord() {
        if let record = viewModel.editingRecord {
            record.date = date
            record.hours = hours
            record.rate = rate
            record.isFLSA7k = isFLSA7k
            record.flsaPeriodStart = flsaPeriodStart
            record.flsaPeriodEnd = flsaPeriodEnd
            record.notes = notes
        } else {
            let record = OvertimeRecord(
                date: date,
                hours: hours,
                rate: rate,
                isFLSA7k: isFLSA7k,
                flsaPeriodStart: flsaPeriodStart,
                flsaPeriodEnd: flsaPeriodEnd
            )
            record.notes = notes
            modelContext.insert(record)
        }
    }
}
