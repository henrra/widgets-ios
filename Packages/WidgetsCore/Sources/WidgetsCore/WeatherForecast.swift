import Foundation

/// La réponse d'Open-Meteo. `Codable` lit et écrit le JSON, comme System.Text.Json.
public struct WeatherForecast: Codable, Equatable, Sendable {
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

    /// L'adresse à appeler. Deux décimales suffisent, soit environ 1 km, et protègent la position exacte.
    public static func url(latitude: Double, longitude: Double) -> URL {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            .init(name: "latitude", value: coordinate(latitude)),
            .init(name: "longitude", value: coordinate(longitude)),
            .init(name: "current", value: "temperature_2m,weather_code"),
            .init(name: "hourly", value: "temperature_2m,weather_code"),
            .init(name: "daily", value: "sunrise,sunset"),
            .init(name: "models", value: "meteofrance_seamless"),
            .init(name: "forecast_days", value: "3"),
            .init(name: "timezone", value: "auto"),
            .init(name: "timeformat", value: "unixtime"),
            .init(name: "temperature_unit", value: "celsius"),
        ]
        return components.url!
    }

    /// Le temps prévu à `date`, ou nil si la prévision ne couvre pas cette heure.
    public func weather(at date: Date, calendar: FrenchCalendar = FrenchCalendar()) -> CurrentWeather? {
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

    static func coordinate(_ value: Double) -> String {
        // Sans locale, `String(format:)` écrit toujours un point décimal.
        String(format: "%.2f", value)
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
