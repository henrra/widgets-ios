import Foundation

/// Dates en français, avec les semaines ISO (lundi en premier).
public struct FrenchCalendar: Sendable {
    let calendar: Calendar

    /// Le fuseau est un paramètre, pour que les tests ne dépendent pas de la machine.
    public init(timeZone: TimeZone = .current) {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = timeZone
        self.calendar = calendar
    }

    /// Numéro de semaine ISO, de 1 à 53.
    public func weekNumber(of date: Date) -> Int {
        calendar.component(.weekOfYear, from: date)
    }

    /// Le jour en court, par exemple « dim 27 ».
    public func shortDay(of date: Date) -> String {
        let names = ["dim", "lun", "mar", "mer", "jeu", "ven", "sam"]
        // `weekday` va de 1 (dimanche) à 7 (samedi), quel que soit le premier jour de la semaine.
        let weekday = calendar.component(.weekday, from: date)
        return "\(names[weekday - 1]) \(calendar.component(.day, from: date))"
    }

    /// Le début du jour suivant. Tient compte des jours de 23 h et de 25 h.
    public func nextMidnight(after date: Date) -> Date {
        let today = calendar.startOfDay(for: date)
        // Ajouter un jour au calendrier grégorien ne renvoie jamais nil.
        return calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: today)!)
    }

    /// Les `count` prochains minuits.
    public func midnights(after date: Date, count: Int) -> [Date] {
        var result: [Date] = []
        for _ in 0..<count {
            result.append(nextMidnight(after: result.last ?? date))
        }
        return result
    }

    public func isSameDay(_ first: Date, _ second: Date) -> Bool {
        calendar.isDate(first, inSameDayAs: second)
    }

    /// `date`, puis les prochaines heures rondes et les prochains minuits, dans l'ordre et sans doublon.
    public func hoursAndMidnights(from date: Date, hours: Int, midnights: Int) -> [Date] {
        let start = (date.timeIntervalSinceReferenceDate / 3600).rounded(.down) * 3600
        let nextHours = (1...hours).map { Date(timeIntervalSinceReferenceDate: start + Double($0) * 3600) }
        return [date] + Set(nextHours + self.midnights(after: date, count: midnights)).sorted()
    }
}
