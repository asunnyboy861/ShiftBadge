import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var purchaseManager = PurchaseManager.shared
    @State private var showingPaywall = false
    @State private var showingContact = false

    var body: some View {
        NavigationStack {
            List {
                Section("Premium") {
                    if purchaseManager.isPremium {
                        HStack {
                            Image(systemName: "crown.fill")
                                .foregroundColor(.yellow)
                            Text("Premium Active")
                                .foregroundColor(.green)
                        }
                    } else {
                        Button {
                            showingPaywall = true
                        } label: {
                            HStack {
                                Image(systemName: "crown")
                                Text("Upgrade to Premium")
                            }
                        }
                    }
                }

                Section("Calendar") {
                    NavigationLink {
                        CalendarSyncView()
                    } label: {
                        Label("Calendar Sync", systemImage: "calendar")
                    }
                }

                Section("Notifications") {
                    NavigationLink {
                        NotificationSettingsView()
                    } label: {
                        Label("Notifications", systemImage: "bell")
                    }
                }

                Section("Data") {
                    Button {
                        exportPDF()
                    } label: {
                        Label("Export PDF Report", systemImage: "doc.richtext")
                    }

                    Button(role: .destructive) {
                        clearAllData()
                    } label: {
                        Label("Clear All Data", systemImage: "trash")
                    }
                }

                Section("Support") {
                    Button {
                        showingContact = true
                    } label: {
                        Label("Contact Support", systemImage: "envelope")
                    }

                    Link(destination: URL(string: "https://asunnyboy861.github.io/ShiftBadge/support.html")!) {
                        Label("Support Page", systemImage: "questionmark.circle")
                    }

                    Link(destination: URL(string: "https://asunnyboy861.github.io/ShiftBadge/privacy.html")!) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }

                    Link(destination: URL(string: "https://asunnyboy861.github.io/ShiftBadge/terms.html")!) {
                        Label("Terms of Use", systemImage: "doc.text")
                    }
                }

                if purchaseManager.isPremium {
                    Section {
                        Button {
                            Task {
                                await purchaseManager.restorePurchases()
                            }
                        } label: {
                            Label("Restore Purchases", systemImage: "arrow.uturn.down")
                        }
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("ShiftBadge")
                        Spacer()
                        Text("Your Shift. Your Badge.")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .sheet(isPresented: $showingContact) {
                ContactSupportView()
            }
        }
    }

    private func exportPDF() {
        let shifts = (try? modelContext.fetch(FetchDescriptor<Shift>(sortBy: [SortDescriptor(\.date)]))) ?? []
        guard let data = PDFExportService.generateShiftReport(shifts: shifts, month: Date()) else { return }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ShiftBadge_Report.pdf")
        try? data.write(to: url)

        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }

    private func clearAllData() {
        do {
            try modelContext.delete(model: Shift.self)
            try modelContext.delete(model: ShiftPattern.self)
            try modelContext.delete(model: OvertimeRecord.self)
            try modelContext.delete(model: TimeOffBalance.self)
            try modelContext.delete(model: CourtAppearance.self)
        } catch {}
    }
}
