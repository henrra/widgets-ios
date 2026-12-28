import Foundation

/// La dernière météo reçue, gardée pour les moments sans réseau.
public struct StoredWeather: Codable, Equatable, Sendable {
    public let forecast: WeatherForecast
    public let city: String?
    public let latitude: Double
    public let longitude: Double
    public let loadedAt: Date

    public init(forecast: WeatherForecast, city: String?, latitude: Double, longitude: Double, loadedAt: Date) {
        self.forecast = forecast
        self.city = city
        self.latitude = latitude
        self.longitude = longitude
        self.loadedAt = loadedAt
    }

    public func status(at date: Date, calendar: FrenchCalendar = FrenchCalendar()) -> WeatherStatus {
        guard let weather = forecast.weather(at: date, calendar: calendar) else { return .unavailable }
        let isOld = date.timeIntervalSince(loadedAt) > 2 * 3600
        return .loaded(weather, city: city, staleSince: isOld ? loadedAt : nil)
    }
}

/// Ce que le widget peut montrer. En Swift, chaque cas d'un `enum` peut porter ses propres données.
public enum WeatherStatus: Equatable, Sendable {
    /// La position n'est pas autorisée.
    case noLocation
    /// Aucune donnée pour cette heure.
    case unavailable
    /// `staleSince` est rempli quand la météo a plus de deux heures.
    case loaded(CurrentWeather, city: String?, staleSince: Date?)
}

/// Un lien de widget ouvre toujours sa propre app. Le widget envoie donc `widgetLink`,
/// et l'app le transforme en adresse de Météo d'Apple.
public enum WeatherLink {
    public static func widgetLink(latitude: Double, longitude: Double) -> URL {
        link("widgets-rado://meteo", latitude, longitude)
    }

    /// nil si l'adresse reçue n'est pas un lien météo valide.
    public static func appleWeather(from url: URL) -> URL? {
        guard url.scheme == "widgets-rado", url.host() == "meteo",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems,
              let latitude = items.first(where: { $0.name == "lat" })?.value.flatMap(Double.init),
              let longitude = items.first(where: { $0.name == "lng" })?.value.flatMap(Double.init),
              (-90...90).contains(latitude), (-180...180).contains(longitude)
        else { return nil }
        return link("https://weather.apple.com/", latitude, longitude)
    }

    private static func link(_ base: String, _ latitude: Double, _ longitude: Double) -> URL {
        var components = URLComponents(string: base)!
        components.queryItems = [
            .init(name: "lat", value: WeatherForecast.coordinate(latitude)),
            .init(name: "lng", value: WeatherForecast.coordinate(longitude)),
        ]
        return components.url!
    }
}
