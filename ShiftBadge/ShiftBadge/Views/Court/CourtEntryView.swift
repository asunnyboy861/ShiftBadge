import SwiftUI
import SwiftData

struct CourtEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State var viewModel: CourtViewModel

    @State private var date: Date = Date()
    @State private var caseNumber: String = ""
    @State private var courtName: String = ""
    @State private var startTime: Date = Date()
    @State private var durationHours: Double = 4.0
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Court Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Case Number", text: $caseNumber)
                    TextField("Court Name", text: $courtName)
                }

                Section("Schedule") {
                    DatePicker("Start Time", selection: $startTime, displayedComponents: .hourAndMinute)
                    HStack {
                        Text("Duration (hrs)")
                        Spacer()
                        TextField("", value: $durationHours, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }

                Section("Notes") {
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(viewModel.editingAppearance == nil ? "Add Court Date" : "Edit Court Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveAppearance()
                        dismiss()
                    }
                    .disabled(durationHours <= 0)
                }
            }
            .onAppear {
                if let appearance = viewModel.editingAppearance {
                    date = appearance.date
                    caseNumber = appearance.caseNumber
                    courtName = appearance.courtName
                    startTime = appearance.startTime
                    durationHours = appearance.durationHours
                    notes = appearance.notes
                }
            }
        }
    }

    private func saveAppearance() {
        if let appearance = viewModel.editingAppearance {
            appearance.date = date
            appearance.caseNumber = caseNumber
            appearance.courtName = courtName
            appearance.startTime = startTime
            appearance.durationHours = durationHours
            appearance.notes = notes
        } else {
            let appearance = CourtAppearance(
                date: date,
                caseNumber: caseNumber,
                courtName: courtName,
                startTime: startTime,
                durationHours: durationHours
            )
            appearance.notes = notes
            modelContext.insert(appearance)
        }
    }
}
