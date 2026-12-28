import CoreLocation
import Foundation
import MapKit
import WidgetsCore

/// Position, puis Open-Meteo, puis nom de la ville. La dernière météo reçue sert de secours.
@MainActor
enum WeatherLoader {
    enum Result {
        case noLocation
        case unavailable
        case stored(StoredWeather)

        func status(at date: Date) -> WeatherStatus {
            switch self {
            case .noLocation: .noLocation
            case .unavailable: .unavailable
            case .stored(let weather): weather.status(at: date)
            }
        }
    }

    private static let cacheKey = "weather"

    static func load() async -> Result {
        let reader = LocationReader()
        guard reader.isAuthorized else { return .noLocation }

        let cached = readCache()
        // Toucher le widget le recharge : inutile de rappeler le réseau à chaque fois.
        if let cached, Date.now.timeIntervalSince(cached.loadedAt) < 15 * 60 {
            return .stored(cached)
        }

        let latitude: Double
        let longitude: Double
        if let location = await reader.current() {
            latitude = rounded(location.coordinate.latitude)
            longitude = rounded(location.coordinate.longitude)
        } else if let cached {
            // iOS n'a pas donné la position : on garde la dernière connue.
            latitude = cached.latitude
            longitude = cached.longitude
        } else {
            return .unavailable
        }

        guard let forecast = try? await download(latitude: latitude, longitude: longitude) else {
            return cached.map { .stored($0) } ?? .unavailable
        }

        let city: String?
        if let cached, cached.city != nil, cached.latitude == latitude, cached.longitude == longitude {
            city = cached.city
        } else {
            city = await cityName(latitude: latitude, longitude: longitude)
        }

        let weather = StoredWeather(
            forecast: forecast, city: city, latitude: latitude, longitude: longitude, loadedAt: .now
        )
        UserDefaults.standard.set(try? JSONEncoder().encode(weather), forKey: cacheKey)
        return .stored(weather)
    }

    private static func readCache() -> StoredWeather? {
        UserDefaults.standard.data(forKey: cacheKey).flatMap {
            try? JSONDecoder().decode(StoredWeather.self, from: $0)
        }
    }

    private static func download(latitude: Double, longitude: Double) async throws -> WeatherForecast {
        let request = URLRequest(
            url: WeatherForecast.url(latitude: latitude, longitude: longitude), timeoutInterval: 15
        )
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try JSONDecoder().decode(WeatherForecast.self, from: data)
    }

    private static func cityName(latitude: Double, longitude: Double) async -> String? {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        guard let request = MKReverseGeocodingRequest(location: location) else { return nil }
        return try? await request.mapItems.first?.addressRepresentations?.cityName
    }

    /// Deux décimales, soit environ 1 km.
    private static func rounded(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }
}
