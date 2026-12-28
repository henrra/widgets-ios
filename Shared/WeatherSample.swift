import WidgetsCore

extension WeatherStatus {
    /// Météo d'exemple, pour la galerie de widgets.
    static let sample = WeatherStatus.loaded(
        CurrentWeather(temperature: 8, low: 5, high: 10, sky: Sky(kind: .partly, name: "Peu nuageux"), isNight: false),
        city: "Paris",
        staleSince: nil
    )
}
