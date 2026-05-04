import Foundation
import UserNotifications

@Observable
final class NotificationService {
    static let shared = NotificationService()

    var isAuthorized: Bool = false

    func requestAuthorization() async -> Bool {
        do {
            let center = UNUserNotificationCenter.current()
            isAuthorized = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return isAuthorized
        } catch {
            return false
        }
    }

    func scheduleShiftReminder(for shift: Shift, minutesBefore: Int = 60) {
        guard isAuthorized else { return }

        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "Shift Reminder"
        content.body = "\(shift.shiftType.rawValue) shift starting in \(minutesBefore) minutes"
        content.sound = .default

        let calendar = Calendar.current
        var shiftDate = calendar.date(bySettingHour: shift.startHour, minute: shift.startMinute, second: 0, of: shift.date) ?? shift.date
        shiftDate = shiftDate.addingTimeInterval(-Double(minutesBefore * 60))

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: shiftDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "shift-\(shift.id.uuidString)",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    func scheduleCourtReminder(for appearance: CourtAppearance, daysBefore: Int = 1) {
        guard isAuthorized else { return }

        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "Court Appearance"
        content.body = "Court date tomorrow: \(appearance.caseNumber)"
        content.sound = .default

        let reminderDate = appearance.date.addingTimeInterval(-Double(daysBefore * 86400))
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "court-\(appearance.id.uuidString)",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    func cancelNotification(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
