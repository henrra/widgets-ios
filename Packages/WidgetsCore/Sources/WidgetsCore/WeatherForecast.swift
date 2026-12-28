import Foundation

/// La température et le ciel : la réponse d'Open-Meteo. `Codable` lit et écrit le JSON, comme System.Text.Json.
public struct WeatherForecast: Forecast {
    struct Current: Codable, Equatable {
        let time: Double
        let temperature: Double?
        let code: Int?

        enum CodingKeys: String, CodingKey {
            case time, temperature = "temperature_2m", code = "weather_code"
        }
    }

    struct Hourly: Codable, Equatable {
        let time: [Double]
        let temperature: [Double?]
        let code: [Int?]

        enum CodingKeys: String, CodingKey {
            case time, temperature = "temperature_2m", code = "weather_code"
        }
    }

    struct Daily: Codable, Equatable {
        let sunrise: [Double?]
        let sunset: [Double?]
    }

    let current: Current?
    let hourly: Hourly
    let daily: Daily?

    public static let cacheKey = "weather"

    public static func url(latitude: Double, longitude: Double) -> URL {
        OpenMeteo.url(latitude: latitude, longitude: longitude, [
            .init(name: "current", value: "temperature_2m,weather_code"),
            .init(name: "hourly", value: "temperature_2m,weather_code"),
            .init(name: "daily", value: "sunrise,sunset"),
            .init(name: "temperature_unit", value: "celsius"),
        ])
    }

    /// Le temps prévu à `date`, ou nil si la prévision ne couvre pas cette heure.
    public func value(at date: Date, calendar: FrenchCalendar) -> CurrentWeather? {
        let now = date.timeIntervalSince1970
        // `zip` s'arrête à la plus courte des listes : pas de dépassement si la réponse est incomplète.
        let hours = zip(hourly.time, zip(hourly.temperature, hourly.code))
        let hour = hours.first { $0.0 <= now && now < $0.0 + 3600 }

        // La valeur mesurée est plus juste, mais seulement pendant 45 minutes.
        let measured = current.flatMap { abs(now - $0.time) < 45 * 60 && $0.temperature != nil ? $0 : nil }
        guard let temperature = measured?.temperature ?? hour?.1.0 else { return nil }

        let today = hours
            .filter { calendar.isSameDay(Date(timeIntervalSince1970: $0.0), date) }
            .compactMap(\.1.0) + [temperature]

        return CurrentWeather(
            temperature: Int(temperature.rounded()),
            low: Int(today.min()!.rounded()),
            high: Int(today.max()!.rounded()),
            sky: (measured?.code ?? hour?.1.1).map(Sky.init(code:)),
            isNight: isNight(at: date, calendar: calendar)
        )
    }

    private func isNight(at date: Date, calendar: FrenchCalendar) -> Bool {
        guard let daily else { return false }
        for (sunrise, sunset) in zip(daily.sunrise, daily.sunset) {
            guard let sunrise, let sunset,
                  calendar.isSameDay(Date(timeIntervalSince1970: sunrise), date) else { continue }
            return !(sunrise..<sunset).contains(date.timeIntervalSince1970)
        }
        return false
    }
}

/// Le temps à afficher, déjà arrondi, en °C.
public struct CurrentWeather: Equatable, Sendable {
    public let temperature: Int
    public let low: Int
    public let high: Int
    public let sky: Sky?
    public let isNight: Bool

    public init(temperature: Int, low: Int, high: Int, sky: Sky?, isNight: Bool) {
        self.temperature = temperature
        self.low = low
        self.high = high
        self.sky = sky
        self.isNight = isNight
    }
}
