import Foundation
import WidgetsCore

// Données d'exemple, pour la galerie de widgets.
// `extension … where` : l'ajout ne vaut que pour ce type générique précis.

extension ForecastStatus where Value == CurrentWeather {
    static var sample: Self {
        .loaded(
            CurrentWeather(
                temperature: 8, low: 5, high: 10, sky: Sky(kind: .partly, name: "Peu nuageux"), isNight: false
            ),
            city: "Paris",
            staleSince: nil
        )
    }
}

extension ForecastStatus where Value == RainOutlook {
    static var sample: Self {
        // Le 27 décembre 2026 à 22 h 10 UTC.
        sample(amounts: [0, 0, 0.2, 0.6, 1.2, 1.6, 1, 0.4, 0, 0, 0, 0], now: Date(timeIntervalSince1970: 1_798_409_400))
    }

    /// `amounts` : la pluie par quart d'heure, à partir du quart d'heure de `now`.
    static func sample(amounts: [Double], now: Date) -> Self {
        let first = (now.timeIntervalSince1970 / 900).rounded(.down) * 900
        let slots = amounts.enumerated().map { index, amount in
            RainOutlook.Slot(start: Date(timeIntervalSince1970: first + Double(index) * 900), amount: amount)
        }
        return .loaded(RainOutlook(slots: slots, now: now), city: "Paris", staleSince: nil)
    }
}

extension Agenda {
    static func sample(at date: Date, calendar: FrenchCalendar = FrenchCalendar()) -> Agenda {
        let midnight = calendar.nextMidnight(after: date)
        /// `hours` : à partir du prochain minuit, négatif pour aujourd'hui.
        func event(_ title: String, _ hours: Double) -> CalendarEvent {
            let start = midnight.addingTimeInterval(hours * 3600)
            return CalendarEvent(title: title, start: start, end: start.addingTimeInterval(3600))
        }
        let events = [event("Dentiste", -10), event("Dîner", -5.5), event("Réunion", 9), event("Piscine", 18)]
        // À midi, pour que l'exemple soit complet même le soir.
        let noon = midnight.addingTimeInterval(-12 * 3600)
        return Agenda(events: events, at: noon, maxLines: 5, calendar: calendar)
    }
}
