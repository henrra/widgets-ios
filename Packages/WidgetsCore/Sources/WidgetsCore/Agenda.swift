import Foundation

/// Les prochains événements, prêts à afficher ligne par ligne.
public struct Agenda: Equatable, Sendable {
    public enum Line: Equatable, Sendable {
        /// Un titre de jour : « Demain » ou « mar 29 ».
        case day(String)
        case event(time: String, title: String, isNow: Bool)
    }

    public let lines: [Line]
    /// Le nombre d'événements d'aujourd'hui qui ne sont pas terminés.
    public let todayCount: Int

    /// Aujourd'hui n'a pas de titre, car le widget montre déjà le jour.
    public init(events: [CalendarEvent], at date: Date, maxLines: Int, calendar: FrenchCalendar = FrenchCalendar()) {
        let today = calendar.calendar.startOfDay(for: date)
        let tomorrow = calendar.nextMidnight(after: date)

        // Un événement commencé un autre jour est rangé aujourd'hui.
        let remaining = events
            .filter { $0.isRemaining(at: date) }
            .map { (day: calendar.calendar.startOfDay(for: max($0.start, today)), event: $0) }
            // Par jour, puis les journées entières, puis par heure. Swift compare les tuples case par case.
            .sorted {
                ($0.day, $0.event.isAllDay ? 0 : 1, $0.event.start, $0.event.title)
                    < ($1.day, $1.event.isAllDay ? 0 : 1, $1.event.start, $1.event.title)
            }

        var lines: [Line] = []
        var currentDay = today
        for (day, event) in remaining {
            if day != currentDay {
                // Un titre de jour a besoin d'au moins un événement en dessous.
                guard lines.count + 2 <= maxLines else { break }
                lines.append(.day(day == tomorrow ? "Demain" : calendar.shortDay(of: day)))
                currentDay = day
            }
            guard lines.count < maxLines else { break }

            let isNow = !event.isAllDay && event.start <= date && date < event.end
            let time = event.isAllDay ? "Journée" : event.start < today ? "En cours" : calendar.shortTime(of: event.start)
            lines.append(.event(time: time, title: event.title, isNow: isNow))
        }

        self.lines = lines
        todayCount = remaining.count { $0.day == today }
    }

    /// « 3 aujourd'hui » ou « Rien aujourd'hui ».
    public var todayText: String {
        todayCount == 0 ? "Rien aujourd'hui" : "\(todayCount) aujourd'hui"
    }

    /// Les moments où l'affichage change dans les 24 heures : débuts et fins d'événements, et minuits.
    public static func updates(
        for events: [CalendarEvent], from date: Date, calendar: FrenchCalendar = FrenchCalendar()
    ) -> [Date] {
        let limit = date.addingTimeInterval(24 * 3600)
        let changes = events.flatMap { [$0.start, $0.end] }.filter { $0 > date && $0 < limit }
        return [date] + Set(changes + calendar.midnights(after: date, count: 2)).sorted()
    }
}
