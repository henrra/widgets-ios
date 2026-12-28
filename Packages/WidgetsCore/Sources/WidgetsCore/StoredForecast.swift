import Foundation

/// Une prévision d'Open-Meteo. `associatedtype` est le type générique du protocole,
/// comme `TValue` dans une interface `IForecast<TValue>` en C#.
public protocol Forecast: Codable, Equatable, Sendable {
    associatedtype Value: Equatable, Sendable

    /// Le nom sous lequel la dernière réponse est gardée.
    static var cacheKey: String { get }
    static func url(latitude: Double, longitude: Double) -> URL
    /// Ce qu'il faut afficher à `date`, ou nil si la prévision ne couvre pas cette heure.
    func value(at date: Date, calendar: FrenchCalendar) -> Value?
}

/// La dernière prévision reçue, gardée pour les moments sans réseau.
public struct StoredForecast<F: Forecast>: Codable, Equatable, Sendable {
    public let forecast: F
    public let city: String?
    public let latitude: Double
    public let longitude: Double
    public let loadedAt: Date

    public init(forecast: F, city: String?, latitude: Double, longitude: Double, loadedAt: Date) {
        self.forecast = forecast
        self.city = city
        self.latitude = latitude
        self.longitude = longitude
        self.loadedAt = loadedAt
    }

    public func status(at date: Date, calendar: FrenchCalendar = FrenchCalendar()) -> ForecastStatus<F.Value> {
        guard let value = forecast.value(at: date, calendar: calendar) else { return .unavailable }
        let isOld = date.timeIntervalSince(loadedAt) > 2 * 3600
        return .loaded(value, city: city, staleSince: isOld ? loadedAt : nil)
    }
}

/// Ce que le widget peut montrer. En Swift, chaque cas d'un `enum` peut porter ses propres données.
public enum ForecastStatus<Value: Equatable & Sendable>: Equatable, Sendable {
    /// La position n'est pas autorisée.
    case noLocation
    /// Aucune donnée pour cette heure.
    case unavailable
    /// `staleSince` est rempli quand la prévision a plus de deux heures.
    case loaded(Value, city: String?, staleSince: Date?)
}

public typealias WeatherStatus = ForecastStatus<CurrentWeather>
public typealias RainStatus = ForecastStatus<RainOutlook>

/// Outils communs pour construire les adresses.
enum OpenMeteo {
    /// Deux décimales suffisent, soit environ 1 km, et protègent la position exacte.
    static func url(latitude: Double, longitude: Double, _ items: [URLQueryItem]) -> URL {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            .init(name: "latitude", value: coordinate(latitude)),
            .init(name: "longitude", value: coordinate(longitude)),
        ] + items + [
            .init(name: "models", value: "meteofrance_seamless"),
            .init(name: "forecast_days", value: "3"),
            .init(name: "timezone", value: "auto"),
            .init(name: "timeformat", value: "unixtime"),
        ]
        return components.url!
    }

    static func coordinate(_ value: Double) -> String {
        // Sans locale, `String(format:)` écrit toujours un point décimal.
        String(format: "%.2f", value)
    }
}
