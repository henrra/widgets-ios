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

    /// La date en long, par exemple « Dimanche 27 décembre » ou « Vendredi 1er janvier ».
    public func longDay(of date: Date) -> String {
        let days = ["Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi"]
        let months = [
            "janvier", "février", "mars", "avril", "mai", "juin",
            "juillet", "août", "septembre", "octobre", "novembre", "décembre",
        ]
        let day = calendar.component(.day, from: date)
        let name = days[calendar.component(.weekday, from: date) - 1]
        let month = months[calendar.component(.month, from: date) - 1]
        return "\(name) \(day == 1 ? "1er" : "\(day)") \(month)"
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

    /// L'heure sur 24 heures, par exemple « 01:00 ».
    public func shortTime(of date: Date) -> String {
        String(format: "%02d:%02d", calendar.component(.hour, from: date), calendar.component(.minute, from: date))
    }

    public func isSameDay(_ first: Date, _ second: Date) -> Bool {
        calendar.isDate(first, inSameDayAs: second)
    }

    /// `date`, puis les prochaines heures rondes et les prochains minuits, dans l'ordre et sans doublon.
    public func hoursAndMidnights(from date: Date, hours: Int, midnights: Int) -> [Date] {
        [date] + Set(date.nextSteps(of: 3600, count: hours) + self.midnights(after: date, count: midnights)).sorted()
    }
}
