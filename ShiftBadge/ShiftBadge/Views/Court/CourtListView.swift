import SwiftUI
import SwiftData

struct CourtListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CourtAppearance.date) private var appearances: [CourtAppearance]
    @Query(sort: \Shift.date) private var shifts: [Shift]
    @State private var viewModel = CourtViewModel()

    var body: some View {
        NavigationStack {
            List {
                let upcoming = viewModel.upcomingAppearances(appearances: appearances)
                let past = viewModel.pastAppearances(appearances: appearances)
                let conflicts = viewModel.checkConflicts(appearances: upcoming, shifts: shifts)

                if !conflicts.isEmpty {
                    Section("Shift Conflicts") {
                        ForEach(conflicts) { appearance in
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.red)
                                VStack(alignment: .leading) {
                                    Text(appearance.caseNumber)
                                        .font(.headline)
                                    Text(appearance.date, style: .date)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }

                if !upcoming.isEmpty {
                    Section("Upcoming") {
                        ForEach(upcoming) { appearance in
                            CourtRow(appearance: appearance)
                                .onTapGesture {
                                    viewModel.editAppearance(appearance)
                                }
                        }
                        .onDelete { indexSet in
                            let items = Array(upcoming)
                            for index in indexSet {
                                viewModel.deleteAppearance(items[index], modelContext: modelContext)
                            }
                        }
                    }
                }

                if !past.isEmpty {
                    Section("Past") {
                        ForEach(past) { appearance in
                            CourtRow(appearance: appearance)
                                .onTapGesture {
                                    viewModel.editAppearance(appearance)
                                }
                        }
                    }
                }
            }
            .navigationTitle("Court Dates")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.newAppearance()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingEntry) {
                CourtEntryView(viewModel: viewModel)
            }
            .overlay {
                if appearances.isEmpty {
                    ContentUnavailableView(
                        "No Court Dates",
                        systemImage: "building.columns",
                        description: Text("Track court appearances and detect shift conflicts")
                    )
                }
            }
        }
    }
}

struct CourtRow: View {
    let appearance: CourtAppearance

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "building.columns.fill")
                .foregroundColor(.red)
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(appearance.caseNumber.isEmpty ? "Court Appearance" : appearance.caseNumber)
                    .font(.headline)
                Text(appearance.courtName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(appearance.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if appearance.isConflictDetected {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
            }
        }
        .padding(.vertical, 2)
    }
}
