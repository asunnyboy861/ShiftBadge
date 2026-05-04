import SwiftUI

struct CalendarSyncView: View {
    @State private var syncService = CalendarSyncService()
    @State private var isSyncing: Bool = false

    var body: some View {
        List {
            Section("Calendar Access") {
                if syncService.isAuthorized {
                    Label("Calendar Access Granted", systemImage: "checkmark.circle.fill")
                        .foregroundColor(.green)
                } else {
                    Button {
                        Task {
                            _ = await syncService.requestAccess()
                        }
                    } label: {
                        Label("Grant Calendar Access", systemImage: "calendar.badge.plus")
                    }
                }
            }

            Section("Info") {
                Text("When enabled, your shifts will be synced to your iOS Calendar. This allows you to see your shifts in the Calendar app and on other devices via iCloud.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Calendar Sync")
    }
}

struct NotificationSettingsView: View {
    @State private var notificationService = NotificationService.shared
    @State private var shiftRemindersEnabled: Bool = true
    @State private var courtRemindersEnabled: Bool = true
    @State private var reminderMinutes: Int = 60

    var body: some View {
        List {
            Section("Notifications") {
                if !notificationService.isAuthorized {
                    Button {
                        Task {
                            _ = await notificationService.requestAuthorization()
                        }
                    } label: {
                        Label("Enable Notifications", systemImage: "bell.badge")
                    }
                } else {
                    Toggle("Shift Reminders", isOn: $shiftRemindersEnabled)
                    Toggle("Court Date Reminders", isOn: $courtRemindersEnabled)

                    if shiftRemindersEnabled {
                        Picker("Remind Before", selection: $reminderMinutes) {
                            Text("15 minutes").tag(15)
                            Text("30 minutes").tag(30)
                            Text("1 hour").tag(60)
                            Text("2 hours").tag(120)
                        }
                    }
                }
            }
        }
        .navigationTitle("Notifications")
    }
}
