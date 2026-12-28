import EventKit
import WidgetsCore

/// Lit les événements de l'iPhone. Rien ne sort du téléphone.
enum EventReader {
    /// nil si l'accès au calendrier n'est pas autorisé.
    static func events(from start: Date, to end: Date) -> [CalendarEvent]? {
        guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else { return nil }

        let store = EKEventStore()
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        return store.events(matching: predicate)
            .filter { $0.status != .canceled && !isDeclined($0) }
            .map {
                CalendarEvent(
                    title: $0.title ?? "Sans titre", start: $0.startDate, end: $0.endDate, isAllDay: $0.isAllDay
                )
            }
    }

    /// Une invitation refusée par le propriétaire du téléphone.
    private static func isDeclined(_ event: EKEvent) -> Bool {
        event.attendees?.contains { $0.isCurrentUser && $0.participantStatus == .declined } ?? false
    }
}
