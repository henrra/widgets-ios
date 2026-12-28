import Foundation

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
            .init(name: "lat", value: OpenMeteo.coordinate(latitude)),
            .init(name: "lng", value: OpenMeteo.coordinate(longitude)),
        ]
        return components.url!
    }
}

/// Même principe pour l'app Calendrier d'Apple.
public enum CalendarLink {
    public static func widgetLink(for date: Date) -> URL {
        URL(string: "widgets-rado://calendrier?date=\(Int(date.timeIntervalSinceReferenceDate))")!
    }

    /// `calshow:` ouvre Calendrier à une date, en secondes depuis le 1er janvier 2001.
    /// Apple ne documente pas cette adresse, mais elle est utilisée depuis des années.
    public static func appleCalendar(from url: URL) -> URL? {
        guard url.scheme == "widgets-rado", url.host() == "calendrier",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems,
              let seconds = items.first(where: { $0.name == "date" })?.value.flatMap(Int.init)
        else { return nil }
        return URL(string: "calshow:\(seconds)")
    }
}
