import SwiftUI
import SwiftData

struct PatternEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State var viewModel: PatternViewModel

    init(viewModel: PatternViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    init(pattern: ShiftPattern, viewModel: PatternViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Pattern Name") {
                    TextField("e.g. 5/2 Rotation", text: $viewModel.name)
                }

                Section("Start Date") {
                    DatePicker("Starts", selection: $viewModel.startDate, displayedComponents: .date)
                }

                Section("Pattern Days") {
                    ForEach($viewModel.patternDays) { $day in
                        PatternDayRow(day: $day)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            viewModel.removeDay(at: index)
                        }
                    }

                    Button {
                        viewModel.addDay()
                    } label: {
                        Label("Add Day", systemImage: "plus")
                    }
                }
            }
            .navigationTitle(viewModel.editingPattern == nil ? "New Pattern" : "Edit Pattern")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        viewModel.savePattern(modelContext: modelContext)
                    }
                    .disabled(viewModel.name.isEmpty || viewModel.patternDays.isEmpty)
                }
            }
        }
    }
}

struct PatternDayRow: View {
    @Binding var day: PatternDay

    var body: some View {
        HStack(spacing: 8) {
            Text("Day \(day.dayIndex + 1)")
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 50, alignment: .leading)

            Picker("", selection: $day.shiftTypeRaw) {
                ForEach(ShiftType.allCases) { type in
                    Text(type.rawValue).tag(type.rawValue)
                }
            }
            .labelsHidden()

            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: day.shiftType.defaultColorHex))
                .frame(width: 24, height: 16)
        }
    }
}
