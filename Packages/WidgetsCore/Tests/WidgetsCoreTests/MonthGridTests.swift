import Foundation
import Testing
@testable import WidgetsCore

struct MonthGridTests {
    let paris = FrenchCalendar(timeZone: TimeZone(identifier: "Europe/Paris")!)

    func month(_ iso: String) throws -> MonthGrid {
        paris.month(containing: try Date(iso, strategy: .iso8601))
    }

    @Test func december2026() throws {
        let month = try month("2026-12-27T12:00:00Z")
        #expect(month.today == 27)
        #expect(month.weeks.map(\.number) == [49, 50, 51, 52, 53])
        #expect(month.weeks.first?.days == [nil, 1, 2, 3, 4, 5, 6])
        #expect(month.weeks.last?.days == [28, 29, 30, 31, nil, nil, nil])
    }

    /// Janvier commence dans la semaine 53 de l'année d'avant.
    @Test func january2027() throws {
        let month = try month("2027-01-15T12:00:00Z")
        #expect(month.weeks.map(\.number) == [53, 1, 2, 3, 4])
        #expect(month.weeks.first?.days == [nil, nil, nil, nil, 1, 2, 3])
    }

    @Test(arguments: [
        ("2027-02-10T12:00:00Z", 4, 28),  // commence un lundi, 28 jours
        ("2026-08-15T12:00:00Z", 6, 31),  // commence un samedi, 31 jours
        ("2028-02-10T12:00:00Z", 5, 29),  // année bissextile
        ("2027-03-15T12:00:00Z", 5, 31),  // passage à l'heure d'été
    ])
    func shape(iso: String, weekCount: Int, dayCount: Int) throws {
        let month = try month(iso)
        #expect(month.weeks.count == weekCount)
        #expect(month.weeks.allSatisfy { $0.days.count == 7 })
        #expect(month.weeks.flatMap(\.days).compactMap { $0 } == Array(1...dayCount))
    }

    /// À 23 h 30 UTC le 31 décembre, Paris est déjà en janvier.
    @Test func usesTimeZone() throws {
        let month = try month("2026-12-31T23:30:00Z")
        #expect(month.today == 1)
        #expect(month.weeks.first?.number == 53)
    }

    @Test func midnights() throws {
        let dates = paris.midnights(after: try Date("2026-12-30T12:00:00Z", strategy: .iso8601), count: 2)
        #expect(dates == [
            try Date("2026-12-30T23:00:00Z", strategy: .iso8601),
            try Date("2026-12-31T23:00:00Z", strategy: .iso8601),
        ])
    }
}
