import CoreLocation
import Foundation
import MapKit
import WidgetsCore

/// Position, puis Open-Meteo, puis nom de la ville. La dernière prévision reçue sert de secours.
/// Commun à la météo et à la pluie : `F` dit quelle prévision charger.
@MainActor
enum ForecastLoader<F: Forecast> {
    enum Result {
        case noLocation
        case unavailable
        case stored(StoredForecast<F>)

        func status(at date: Date) -> ForecastStatus<F.Value> {
            switch self {
            case .noLocation: .noLocation
            case .unavailable: .unavailable
            case .stored(let forecast): forecast.status(at: date)
            }
        }

        /// Pour ouvrir Météo au même endroit.
        var weatherLink: URL? {
            guard case .stored(let stored) = self else { return nil }
            return WeatherLink.widgetLink(latitude: stored.latitude, longitude: stored.longitude)
        }
    }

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

        let stored = StoredForecast(
            forecast: forecast, city: city, latitude: latitude, longitude: longitude, loadedAt: .now
        )
        UserDefaults.standard.set(try? JSONEncoder().encode(stored), forKey: F.cacheKey)
        return .stored(stored)
    }

    private static func readCache() -> StoredForecast<F>? {
        UserDefaults.standard.data(forKey: F.cacheKey).flatMap {
            try? JSONDecoder().decode(StoredForecast<F>.self, from: $0)
        }
    }

    private static func download(latitude: Double, longitude: Double) async throws -> F {
        let request = URLRequest(
            url: F.url(latitude: latitude, longitude: longitude), timeoutInterval: 15
        )
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try JSONDecoder().decode(F.self, from: data)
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
