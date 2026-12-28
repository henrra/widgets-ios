import Foundation
import Testing
@testable import WidgetsCore

struct WeatherTests {
    let paris = FrenchCalendar(timeZone: TimeZone(identifier: "Europe/Paris")!)
    /// Minuit à Paris, le 27 décembre 2026.
    let midnight = 1_798_326_000.0

    /// Même forme que la vraie réponse. Le 27 : de 5° à 10°. Le 28 : 20° toute la journée.
    func forecast(currentTemperature: String = "7.6") throws -> WeatherForecast {
        let times = (0..<48).map { String(Int(midnight) + $0 * 3600) }
        let temperatures = (0..<48).map { $0 >= 24 ? "20" : $0 == 3 ? "null" : $0 < 12 ? "5.2" : "10.4" }
        let codes = (0..<48).map { $0 < 12 ? "3" : "61" }
        let json = """
        {"timezone":"Europe/Paris",
         "current":{"time":\(Int(midnight) + 9 * 3600),"interval":900,"temperature_2m":\(currentTemperature),"weather_code":0},
         "hourly":{"time":[\(times.joined(separator: ","))],
                   "temperature_2m":[\(temperatures.joined(separator: ","))],
                   "weather_code":[\(codes.joined(separator: ","))]},
         "daily":{"time":[\(Int(midnight)),\(Int(midnight) + 86400)],
                  "sunrise":[\(Int(midnight) + 31400),\(Int(midnight) + 117800)],
                  "sunset":[\(Int(midnight) + 61200),\(Int(midnight) + 147600)]}}
        """
        return try JSONDecoder().decode(WeatherForecast.self, from: Data(json.utf8))
    }

    func at(_ hour: Double) -> Date { Date(timeIntervalSince1970: midnight + hour * 3600) }

    @Test func measuredValueFirst() throws {
        let weather = try #require(try forecast().value(at: at(9.5), calendar: paris))
        #expect(weather == CurrentWeather(
            temperature: 8, low: 5, high: 10, sky: Sky(kind: .clear, name: "Dégagé"), isNight: false
        ))
    }

    @Test func thenHourlyForecast() throws {
        let weather = try #require(try forecast().value(at: at(18), calendar: paris))
        #expect(weather == CurrentWeather(
            temperature: 10, low: 5, high: 10, sky: Sky(kind: .rain, name: "Pluie"), isNight: true
        ))
    }

    @Test func nextDayHasItsOwnExtremes() throws {
        let weather = try #require(try forecast().value(at: at(24), calendar: paris))
        #expect(weather.low == 20 && weather.high == 20)
    }

    @Test func missingValues() throws {
        #expect(try forecast().value(at: at(3), calendar: paris) == nil)
        #expect(try forecast().value(at: at(72), calendar: paris) == nil)
        #expect(try forecast(currentTemperature: "null").value(at: at(9), calendar: paris)?.temperature == 5)
    }

    @Test func storedWeatherGetsOldAndSurvivesJSON() throws {
        let stored = StoredForecast(
            forecast: try forecast(), city: "Paris", latitude: 48.86, longitude: 2.35, loadedAt: at(9)
        )
        let copy = try JSONDecoder().decode(StoredForecast<WeatherForecast>.self, from: JSONEncoder().encode(stored))
        #expect(copy == stored)

        guard case .loaded(_, "Paris", nil) = copy.status(at: at(10), calendar: paris) else {
            Issue.record("météo récente attendue"); return
        }
        guard case .loaded(_, "Paris", at(9)) = copy.status(at: at(12), calendar: paris) else {
            Issue.record("météo ancienne attendue"); return
        }
        #expect(copy.status(at: at(72), calendar: paris) == .unavailable)
    }

    @Test(arguments: [
        (0, Sky.Kind.clear), (2, .partly), (3, .cloud), (45, .fog), (51, .drizzle), (61, .rain),
        (65, .rain), (75, .snow), (81, .rain), (86, .snow), (95, .storm), (99, .storm),
    ])
    func skyCodes(code: Int, kind: Sky.Kind) {
        #expect(Sky(code: code).kind == kind)
    }

    @Test func urls() throws {
        let url = WeatherForecast.url(latitude: 48.8566, longitude: -2.3522).absoluteString
        #expect(url.contains("latitude=48.86&longitude=-2.35&"))
        #expect(url.contains("models=meteofrance_seamless"))

        let link = WeatherLink.widgetLink(latitude: 48.8566, longitude: 2.3522)
        #expect(WeatherLink.appleWeather(from: link)?.absoluteString == "https://weather.apple.com/?lat=48.86&lng=2.35")
        #expect(WeatherLink.appleWeather(from: try #require(URL(string: "widgets-rado://meteo?lat=999&lng=0"))) == nil)
        #expect(WeatherLink.appleWeather(from: try #require(URL(string: "https://example.com/?lat=1&lng=1"))) == nil)
    }

    @Test func timelineDates() {
        let dates = paris.hoursAndMidnights(from: at(21.5), hours: 4, midnights: 2)
        #expect(dates == [at(21.5), at(22), at(23), at(24), at(25), at(48)])
    }
}
