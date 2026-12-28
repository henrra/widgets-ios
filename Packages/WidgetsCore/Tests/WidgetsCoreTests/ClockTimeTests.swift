import Foundation
import Testing
@testable import WidgetsCore

struct ClockTimeTests {
    @Test(arguments: [
        (0, 0, 0.0, 0.0),
        (3, 0, 90.0, 0.0),
        (10, 10, 305.0, 60.0),
        (12, 30, 15.0, 180.0),
        (22, 10, 305.0, 60.0),  // le soir, mêmes angles que le matin
        (23, 59, 359.5, 354.0),
    ])
    func angles(hour: Int, minute: Int, hourAngle: Double, minuteAngle: Double) {
        let time = ClockTime(hour: hour, minute: minute)
        #expect(abs(time.hourAngle - hourAngle) < 0.001)
        #expect(abs(time.minuteAngle - minuteAngle) < 0.001)
    }

    @Test func spokenText() {
        #expect(ClockTime(hour: 9, minute: 5).spokenText == "9 h 05")
    }

    @Test func usesTimeZone() throws {
        let date = try Date("2026-12-27T23:30:00Z", strategy: .iso8601)
        let paris = try #require(TimeZone(identifier: "Europe/Paris"))
        #expect(ClockTime(date: date, timeZone: paris) == ClockTime(hour: 0, minute: 30))
    }

    @Test func minutesStartOnTheMinute() throws {
        let date = try Date("2026-12-27T10:10:42Z", strategy: .iso8601)
        let expected = try ["2026-12-27T10:10:42Z", "2026-12-27T10:11:00Z", "2026-12-27T10:12:00Z"]
            .map { try Date($0, strategy: .iso8601) }
        #expect(ClockTime.minutes(from: date, count: 2) == expected)
    }
}
