import Foundation

/// La pluie, au quart d'heure et à l'heure : la réponse d'Open-Meteo.
public struct RainForecast: Forecast {
    struct Series: Codable, Equatable {
        let time: [Double]
        let precipitation: [Double?]

        /// La pluie de l'intervalle de `step` secondes qui commence à `start`.
        /// Open-Meteo donne la somme de l'intervalle qui PRÉCÈDE chaque heure : on cherche donc un pas plus loin.
        func amount(from start: Date, step: Double) -> Double? {
            guard let first = time.first else { return nil }
            let index = Int(((start.timeIntervalSince1970 + step - first) / step).rounded(.down))
            return precipitation.indices.contains(index) ? precipitation[index] : nil
        }
    }

    let quarters: Series?
    let hourly: Series

    enum CodingKeys: String, CodingKey {
        case quarters = "minutely_15", hourly
    }

    public static let cacheKey = "rain"

    public static func url(latitude: Double, longitude: Double) -> URL {
        OpenMeteo.url(latitude: latitude, longitude: longitude, [
            .init(name: "minutely_15", value: "precipitation"),
            .init(name: "hourly", value: "precipitation"),
        ])
    }

    public func value(at date: Date, calendar: FrenchCalendar) -> RainOutlook? {
        let quarter = 900.0, hour = 3600.0

        func quarterAmount(_ start: Date) -> Double? {
            quarters?.amount(from: start, step: quarter)
                // Sans détail au quart d'heure, on partage la pluie de l'heure.
                ?? hourly.amount(from: start.startOfStep(hour), step: hour).map { $0 / 4 }
        }

        let first = date.startOfStep(quarter)
        guard quarterAmount(first) != nil else { return nil }

        // Six heures au quart d'heure, puis heure par heure jusqu'à 24 h.
        var slots = (0..<24).map { index in
            let start = first.addingTimeInterval(Double(index) * quarter)
            return RainOutlook.Slot(start: start, amount: quarterAmount(start) ?? 0)
        }
        var start = first.addingTimeInterval(24 * quarter + hour - 1).startOfStep(hour)
        while start < date.addingTimeInterval(24 * hour), let amount = hourly.amount(from: start, step: hour) {
            slots.append(.init(start: start, amount: amount))
            start.addTimeInterval(hour)
        }
        return RainOutlook(slots: slots, now: date)
    }
}
