import Foundation
import Testing
@testable import WidgetsCore

struct RainTests {
    let calendar = FrenchCalendar(timeZone: TimeZone(identifier: "Europe/Paris")!)
    /// Une heure ronde.
    let start = Date(timeIntervalSince1970: 1_798_405_200)

    func outlook(_ amounts: [Double], minutes: Double = 0) -> RainOutlook {
        let slots = amounts.enumerated().map {
            RainOutlook.Slot(start: start.addingTimeInterval(Double($0.offset) * 900), amount: $0.element)
        }
        return RainOutlook(slots: slots, now: start.addingTimeInterval(minutes * 60))
    }

    @Test func rainSoon() {
        let rain = outlook([0, 0, 0.2, 0.6], minutes: 10)
        #expect(rain.title == "Pluie dans" && rain.duration == "20 min")
        #expect(rain.halfHour == "D'ici 30 min : pluie")
        #expect(rain.nearCount == 3)
    }

    @Test func dryForAWhile() {
        let rain = outlook([0, 0, 0, 0, 0, 1], minutes: 5)
        #expect(rain.title == "Sec encore" && rain.duration == "1 h 10")
        #expect(rain.halfHour == "D'ici 30 min : sec")
    }

    @Test func rainStops() {
        let rain = outlook([1, 1, 1, 0], minutes: 0)
        #expect(rain.title == "Pluie encore" && rain.duration == "45 min")
        #expect(rain.isSoon)
    }

    @Test func noChange() {
        #expect(outlook([0, 0]).duration == "24 h +")
    }

    @Test(arguments: [(1.0, "5 min"), (58, "1 h"), (65, "1 h 05"), (120, "2 h"), (355, "5 h 55"), (400, "7 h")])
    func durations(minutes: Double, text: String) {
        let slots = [
            RainOutlook.Slot(start: start, amount: 0),
            RainOutlook.Slot(start: start.addingTimeInterval(minutes * 60), amount: 1),
        ]
        #expect(RainOutlook(slots: slots, now: start).duration == text)
    }

    /// `offset` : la position, dans la réponse, de la première valeur avec de la pluie.
    func forecast(quarters: String?, hourlyWetIndex: Int) throws -> RainForecast {
        let first = Int(start.timeIntervalSince1970)
        let times = (0..<48).map { String(first + $0 * 3600) }.joined(separator: ",")
        let hours = (0..<48).map { $0 == hourlyWetIndex ? "2" : "0" }.joined(separator: ",")
        let minutely = quarters.map { values in
            let count = values.split(separator: ",").count
            let times = (0..<count).map { String(first + $0 * 900) }.joined(separator: ",")
            return "\"minutely_15\":{\"time\":[\(times)],\"precipitation\":[\(values)]},"
        } ?? ""
        let json = "{\(minutely)\"hourly\":{\"time\":[\(times)],\"precipitation\":[\(hours)]}}"
        return try JSONDecoder().decode(RainForecast.self, from: Data(json.utf8))
    }

    /// La valeur datée de 10:45 couvre 10:30 à 10:45 : la pluie commence donc à 10:30.
    @Test func amountsCoverThePreviousInterval() throws {
        let forecast = try forecast(quarters: "0,0,0,0.4,0,0,0,0", hourlyWetIndex: 40)
        let rain = try #require(forecast.value(at: start.addingTimeInterval(600), calendar: calendar))
        #expect(rain.duration == "20 min")
        #expect(rain.quarters.map(\.amount).prefix(4) == [0, 0, 0.4, 0])
        #expect(rain.quarters.count == 12)
    }

    @Test func hourlyValuesWithoutQuarters() throws {
        // Pluie de l'heure datée +2 h : elle tombe entre +1 h et +2 h.
        let rain = try #require(try forecast(quarters: nil, hourlyWetIndex: 2).value(at: start, calendar: calendar))
        #expect(rain.duration == "1 h")
        #expect(rain.quarters[4].amount == 0.5)
    }

    @Test func hourlyValuesAfterSixHours() throws {
        let rain = try #require(try forecast(quarters: nil, hourlyWetIndex: 11).value(at: start, calendar: calendar))
        #expect(rain.duration == "10 h")
    }

    @Test func outsideTheForecast() throws {
        let forecast = try forecast(quarters: nil, hourlyWetIndex: 0)
        #expect(forecast.value(at: start.addingTimeInterval(72 * 3600), calendar: calendar) == nil)
    }

    @Test func shortTime() throws {
        #expect(calendar.shortTime(of: try Date("2026-12-27T00:05:00Z", strategy: .iso8601)) == "01:05")
    }
}
