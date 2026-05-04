import SwiftUI
import SwiftData
import Charts

struct TimeOffBalanceView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var balances: [TimeOffBalance]
    @State private var viewModel = TimeOffViewModel()

    var body: some View {
        NavigationStack {
            List {
                ForEach(balances) { balance in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: balance.category.systemIconName)
                                .foregroundColor(Color(hex: balance.category.defaultColorHex))
                            Text(balance.category.rawValue)
                                .font(.headline)
                            Spacer()
                            Text(String(format: "%.1f / %.1f hrs", balance.used, balance.totalAllowed))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        ProgressView(value: balance.progress)
                            .tint(Color(hex: balance.category.defaultColorHex))

                        HStack {
                            Text(String(format: "%.1f remaining", balance.remaining))
                                .font(.caption)
                                .foregroundColor(.secondary)
                            if balance.carryover > 0 {
                                Text(String(format: "(+%.1f carried over)", balance.carryover))
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                            Spacer()
                        }
                    }
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.editBalance(balance)
                    }
                }
                .onDelete { indexSet in
                    let sortedBalances = Array(balances)
                    for index in indexSet {
                        viewModel.deleteBalance(sortedBalances[index], modelContext: modelContext)
                    }
                }
            }
            .navigationTitle("Time Off")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.newBalance()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingEntry) {
                TimeOffEntryView(viewModel: viewModel)
            }
            .overlay {
                if balances.isEmpty {
                    ContentUnavailableView(
                        "No Time Off Balances",
                        systemImage: "palm.tree",
                        description: Text("Track your vacation, sick, and personal time")
                    )
                }
            }
        }
    }
}
