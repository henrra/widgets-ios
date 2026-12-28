import Foundation

/// Un mois découpé en semaines, du lundi au dimanche.
public struct MonthGrid: Equatable, Sendable {
    public struct Week: Equatable, Sendable {
        /// Numéro de semaine ISO.
        public let number: Int
        /// Toujours 7 cases. `nil` : le jour appartient à un autre mois.
        public let days: [Int?]
    }

    public let weeks: [Week]
    /// Le numéro du jour actuel dans ce mois.
    public let today: Int
}

extension FrenchCalendar {
    /// Le mois qui contient `date`.
    public func month(containing date: Date) -> MonthGrid {
        // `dateInterval` et `range` ne renvoient jamais nil pour un mois grégorien.
        let first = calendar.dateInterval(of: .month, for: date)!.start
        let dayCount = calendar.range(of: .day, in: .month, for: date)!.count
        // `weekday` : 1 = dimanche. On veut 0 = lundi.
        let emptyBefore = (calendar.component(.weekday, from: first) + 5) % 7
        let weekCount = (emptyBefore + dayCount + 6) / 7

        let weeks = (0..<weekCount).map { week in
            let days = (0..<7).map { column -> Int? in
                let day = week * 7 + column - emptyBefore + 1
                return (1...dayCount).contains(day) ? day : nil
            }
            let firstDay = days.compactMap { $0 }[0]
            let firstDate = calendar.date(byAdding: .day, value: firstDay - 1, to: first)!
            return MonthGrid.Week(number: weekNumber(of: firstDate), days: days)
        }
        return MonthGrid(weeks: weeks, today: calendar.component(.day, from: date))
    }
}
