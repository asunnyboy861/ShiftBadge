import Foundation
import EventKit

@Observable
final class CalendarSyncService {
    private let eventStore = EKEventStore()
    var isAuthorized: Bool = false

    func requestAccess() async -> Bool {
        do {
            isAuthorized = try await eventStore.requestFullAccessToEvents()
            return isAuthorized
        } catch {
            isAuthorized = false
            return false
        }
    }

    func syncShiftToCalendar(_ shift: Shift) async throws -> String? {
        guard isAuthorized else { return nil }

        let event = EKEvent(eventStore: eventStore)
        event.title = shift.customLabel.isEmpty ? shift.shiftType.rawValue : shift.customLabel
        event.calendar = eventStore.defaultCalendarForNewEvents

        let calendar = Calendar.current
        var startComponents = DateComponents()
        startComponents.year = calendar.component(.year, from: shift.date)
        startComponents.month = calendar.component(.month, from: shift.date)
        startComponents.day = calendar.component(.day, from: shift.date)
        startComponents.hour = shift.startHour
        startComponents.minute = shift.startMinute

        guard let startDate = calendar.date(from: startComponents) else { return nil }

        var endComponents = startComponents
        endComponents.hour = shift.endHour
        endComponents.minute = shift.endMinute

        guard var endDate = calendar.date(from: endComponents) else { return nil }

        if shift.crossesMidnight && endDate <= startDate {
            endDate = calendar.date(byAdding: .day, value: 1, to: endDate) ?? endDate
        }

        event.startDate = startDate
        event.endDate = endDate
        event.notes = shift.notes

        try eventStore.save(event, span: .thisEvent)
        return event.eventIdentifier
    }

    func removeEvent(identifier: String) throws {
        guard isAuthorized else { return }
        guard let event = eventStore.event(withIdentifier: identifier) else { return }
        try eventStore.remove(event, span: .thisEvent)
    }
}
