import Foundation

/// Un événement du calendrier, sans dépendre d'EventKit, qui n'existe pas sous Linux.
public struct CalendarEvent: Equatable, Sendable {
    public let title: String
    public let start: Date
    public let end: Date
    public let isAllDay: Bool

    public init(title: String, start: Date, end: Date, isAllDay: Bool = false) {
        self.title = title
        self.start = start
        self.end = end
        self.isAllDay = isAllDay
    }

    /// Pas encore terminé à `date`. Un rappel sans durée compte jusqu'à son heure.
    func isRemaining(at date: Date) -> Bool {
        end > date || start >= date
    }

    /// Le dernier instant occupé : un événement qui finit à minuit n'occupe pas le jour suivant.
    var lastInstant: Date {
        max(start, end.addingTimeInterval(-1))
    }
}

extension FrenchCalendar {
    /// Les numéros des jours occupés, dans le mois qui contient `date`.
    public func busyDays(_ events: [CalendarEvent], inMonthOf date: Date) -> Set<Int> {
        let month = calendar.dateInterval(of: .month, for: date)!
        var days: Set<Int> = []
        for event in events where event.start < month.end && event.lastInstant >= month.start {
            let first = calendar.component(.day, from: max(event.start, month.start))
            let last = calendar.component(.day, from: min(event.lastInstant, month.end.addingTimeInterval(-1)))
            days.formUnion(first...last)
        }
        return days
    }

    /// Le début du mois qui contient `date`.
    public func startOfMonth(_ date: Date) -> Date {
        calendar.dateInterval(of: .month, for: date)!.start
    }

    public func adding(days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date)!
    }
}
