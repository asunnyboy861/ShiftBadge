import SwiftUI
import SwiftData
import Charts

struct OvertimeListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \OvertimeRecord.date, order: .reverse) private var records: [OvertimeRecord]
    @State private var viewModel = OvertimeViewModel()
    @State private var selectedMonth = Date()

    var body: some View {
        NavigationStack {
            List {
                Section("Summary") {
                    let monthRecords = viewModel.recordsForMonth(selectedMonth, records: records)
                    let totalOT = viewModel.totalOvertimeHours(records: monthRecords)
                    let flsaOT = viewModel.flsa7kHours(records: monthRecords)
                    let _ = viewModel.regularOvertimeHours(records: monthRecords)

                    HStack {
                        VStack(alignment: .leading) {
                            Text("Total OT")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(String(format: "%.1f hrs", totalOT))
                                .font(.title2.bold())
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("FLSA 7(k)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(String(format: "%.1f hrs", flsaOT))
                                .font(.title2.bold())
                                .foregroundColor(.orange)
                        }
                    }

                    if !monthRecords.isEmpty {
                        Chart(monthRecords) { record in
                            BarMark(
                                x: .value("Date", record.date, unit: .day),
                                y: .value("Hours", record.hours)
                            )
                            .foregroundStyle(record.isFLSA7k ? Color.orange : Color.blue)
                        }
                        .frame(height: 150)
                        .chartYAxisLabel("Hours")
                    }
                }

                Section("Records") {
                    ForEach(records) { record in
                        OvertimeRow(record: record)
                            .onTapGesture {
                                viewModel.editRecord(record)
                            }
                    }
                    .onDelete { indexSet in
                        let sortedRecords = Array(records)
                        for index in indexSet {
                            viewModel.deleteRecord(sortedRecords[index], modelContext: modelContext)
                        }
                    }
                }
            }
            .navigationTitle("Overtime")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.newRecord()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingEntry) {
                OvertimeEntryView(viewModel: viewModel)
            }
            .overlay {
                if records.isEmpty {
                    ContentUnavailableView(
                        "No Overtime",
                        systemImage: "clock",
                        description: Text("Log overtime hours to track your extra work")
                    )
                }
            }
        }
    }
}

struct OvertimeRow: View {
    let record: OvertimeRecord

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.date, style: .date)
                    .font(.subheadline)
                if record.isFLSA7k {
                    Text("FLSA 7(k)")
                        .font(.caption)
                        .foregroundColor(.orange)
                        .fontWeight(.semibold)
                }
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text(String(format: "%.1f hrs", record.hours))
                    .font(.headline)
                Text(String(format: "%.1fx rate", record.rate))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
