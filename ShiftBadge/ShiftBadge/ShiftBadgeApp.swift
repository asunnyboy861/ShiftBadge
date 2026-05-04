import SwiftUI
import SwiftData

@main
struct ShiftBadgeApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [Shift.self, ShiftPattern.self, OvertimeRecord.self, TimeOffBalance.self, CourtAppearance.self])
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(0)

            PatternListView()
                .tabItem {
                    Label("Patterns", systemImage: "repeat")
                }
                .tag(1)

            OvertimeListView()
                .tabItem {
                    Label("Overtime", systemImage: "clock.fill")
                }
                .tag(2)

            TimeOffBalanceView()
                .tabItem {
                    Label("Time Off", systemImage: "palm.tree")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(4)
        }
    }
}
