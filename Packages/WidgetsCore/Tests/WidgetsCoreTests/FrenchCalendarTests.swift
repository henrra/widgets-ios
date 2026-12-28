import Foundation
import Testing
@testable import WidgetsCore

struct FrenchCalendarTests {
    let paris = FrenchCalendar(timeZone: TimeZone(identifier: "Europe/Paris")!)

    func date(_ iso: String) throws -> Date {
        try Date(iso, strategy: .iso8601)
    }

    @Test(arguments: [
        ("2026-12-27T12:00:00Z", 52),
        ("2026-12-28T12:00:00Z", 53),
        ("2027-01-03T12:00:00Z", 53),  // janvier, mais encore la semaine 53
        ("2027-01-04T12:00:00Z", 1),
        ("2024-12-30T12:00:00Z", 1),   // décembre, mais déjà la semaine 1
    ])
    func weekNumber(iso: String, expected: Int) throws {
        #expect(paris.weekNumber(of: try date(iso)) == expected)
    }

    @Test(arguments: [
        ("2026-12-27T12:00:00Z", "dim 27"),
        ("2026-12-27T23:30:00Z", "lun 28"),  // déjà lundi à Paris
        ("2027-01-02T12:00:00Z", "sam 2"),
    ])
    func shortDay(iso: String, expected: String) throws {
        #expect(paris.shortDay(of: try date(iso)) == expected)
    }

    @Test(arguments: [
        ("2026-12-27T12:00:00Z", "Dimanche 27 décembre"),
        ("2026-12-31T23:30:00Z", "Vendredi 1er janvier"),  // déjà 2027 à Paris
        ("2026-08-15T12:00:00Z", "Samedi 15 août"),
    ])
    func longDay(iso: String, expected: String) throws {
        #expect(paris.longDay(of: try date(iso)) == expected)
    }

    @Test(arguments: [
        ("2026-12-27T12:00:00Z", "2026-12-27T23:00:00Z"),
        ("2027-03-28T00:30:00Z", "2027-03-28T22:00:00Z"),  // passage à l'heure d'été
        ("2026-10-25T00:30:00Z", "2026-10-25T23:00:00Z"),  // passage à l'heure d'hiver
    ])
    func nextMidnight(iso: String, expected: String) throws {
        #expect(paris.nextMidnight(after: try date(iso)) == (try date(expected)))
    }
}
