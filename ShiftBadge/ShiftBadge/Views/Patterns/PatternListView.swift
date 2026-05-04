import SwiftUI
import SwiftData

struct PatternListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ShiftPattern.createdAt, order: .reverse) private var patterns: [ShiftPattern]
    @State private var viewModel = PatternViewModel()

    var body: some View {
        NavigationStack {
            List {
                ForEach(patterns) { pattern in
                    NavigationLink {
                        PatternEditorView(pattern: pattern, viewModel: viewModel)
                    } label: {
                        PatternRow(pattern: pattern)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            viewModel.deletePattern(pattern, modelContext: modelContext)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            viewModel.applyPattern(pattern, modelContext: modelContext)
                        } label: {
                            Label("Apply", systemImage: "calendar.badge.plus")
                        }
                        .tint(.green)
                    }
                }
            }
            .navigationTitle("Shift Patterns")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.newPattern()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingEditor) {
                PatternEditorView(viewModel: viewModel)
            }
            .overlay {
                if patterns.isEmpty {
                    ContentUnavailableView(
                        "No Patterns",
                        systemImage: "calendar.badge.clock",
                        description: Text("Create a shift pattern to auto-generate your schedule")
                    )
                }
            }
        }
    }
}

struct PatternRow: View {
    let pattern: ShiftPattern

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(pattern.name)
                .font(.headline)
            HStack(spacing: 4) {
                ForEach(pattern.patternDays) { day in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: day.shiftType.defaultColorHex))
                        .frame(width: 20, height: 12)
                        .overlay(
                            Text(day.shiftType.abbreviation)
                                .font(.system(size: 7))
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        )
                }
            }
            Text("\(pattern.patternDays.count)-day cycle")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
    }
}
