import SwiftUI
import SwiftData

struct ShiftDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var shift: Shift
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Shift Type") {
                    Picker("Type", selection: $shift.shiftTypeRaw) {
                        ForEach(ShiftType.allCases) { type in
                            HStack {
                                Image(systemName: type.systemIconName)
                                Text(type.rawValue)
                            }
                            .tag(type.rawValue)
                        }
                    }
                }

                Section("Custom Label") {
                    TextField("Label (optional)", text: $shift.customLabel)
                }

                Section("Time") {
                    HStack {
                        Text("Start")
                        Spacer()
                        Text(Date().timeString(hour: shift.startHour, minute: shift.startMinute))
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("End")
                        Spacer()
                        Text(Date().timeString(hour: shift.endHour, minute: shift.endMinute))
                            .foregroundColor(.secondary)
                    }
                    Toggle("Crosses Midnight", isOn: $shift.crossesMidnight)
                }

                Section("Details") {
                    Toggle("Overtime", isOn: $shift.isOvertime)
                    TextField("Notes", text: $shift.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Shift Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
