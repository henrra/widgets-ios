import Foundation
import Testing
@testable import WidgetsCore

struct AgendaTests {
    let paris = FrenchCalendar(timeZone: TimeZone(identifier: "Europe/Paris")!)

    /// Heure de Paris en hiver, par exemple « 2026-12-27T14:00 ».
    func date(_ local: String) throws -> Date {
        try Date("\(local):00+01:00", strategy: .iso8601)
    }

    func event(_ title: String, _ start: String, _ end: String, allDay: Bool = false) throws -> CalendarEvent {
        CalendarEvent(title: title, start: try date(start), end: try date(end), isAllDay: allDay)
    }

    func agenda(_ events: [CalendarEvent], at local: String, maxLines: Int = 5) throws -> Agenda {
        Agenda(events: events, at: try date(local), maxLines: maxLines, calendar: paris)
    }

    @Test func groupsByDay() throws {
        let agenda = try agenda([
            event("Réunion", "2026-12-28T09:00", "2026-12-28T10:00"),
            event("Dîner", "2026-12-27T18:30", "2026-12-27T20:00"),
            event("Fini", "2026-12-27T08:00", "2026-12-27T09:00"),
            event("Anniversaire", "2026-12-27T00:00", "2026-12-27T23:59", allDay: true),
            event("Dentiste", "2026-12-29T14:00", "2026-12-29T15:00"),
        ], at: "2026-12-27T12:00", maxLines: 10)
        #expect(agenda.lines == [
            .event(time: "Journée", title: "Anniversaire", isNow: false),
            .event(time: "18:30", title: "Dîner", isNow: false),
            .day("Demain"),
            .event(time: "09:00", title: "Réunion", isNow: false),
            .day("mar 29"),
            .event(time: "14:00", title: "Dentiste", isNow: false),
        ])
        #expect(agenda.todayText == "2 aujourd'hui")
    }

    @Test func currentEvents() throws {
        let agenda = try agenda([
            event("Voyage", "2026-12-26T20:00", "2026-12-28T08:00"),
            event("Déjeuner", "2026-12-27T12:00", "2026-12-27T13:00"),
        ], at: "2026-12-27T12:30")
        #expect(agenda.lines == [
            .event(time: "En cours", title: "Voyage", isNow: true),
            .event(time: "12:00", title: "Déjeuner", isNow: true),
        ])
    }

    /// Pas de titre de jour seul en bas de la liste.
    @Test func neverEndsWithADay() throws {
        let events = try [
            event("A", "2026-12-27T14:00", "2026-12-27T15:00"),
            event("B", "2026-12-27T16:00", "2026-12-27T17:00"),
            event("C", "2026-12-28T09:00", "2026-12-28T10:00"),
        ]
        #expect(try agenda(events, at: "2026-12-27T12:00", maxLines: 3).lines.count == 2)
        #expect(try agenda(events, at: "2026-12-27T12:00", maxLines: 4).lines.count == 4)
        #expect(try agenda(events, at: "2026-12-27T12:00", maxLines: 1).todayCount == 2)
    }

    @Test func nothing() throws {
        let agenda = try agenda([], at: "2026-12-27T12:00")
        #expect(agenda.lines.isEmpty)
        #expect(agenda.todayText == "Rien aujourd'hui")
    }

    @Test func busyDays() throws {
        let events = try [
            event("Un jour", "2026-12-04T10:00", "2026-12-04T11:00"),
            event("Finit à minuit", "2026-12-10T20:00", "2026-12-11T00:00"),
            event("Trois jours", "2026-12-15T00:00", "2026-12-17T23:59", allDay: true),
            event("À cheval", "2026-12-30T10:00", "2027-01-02T10:00"),
            event("Sans durée", "2026-12-20T00:00", "2026-12-20T00:00"),
        ]
        #expect(paris.busyDays(events, inMonthOf: try date("2026-12-27T12:00")) == [4, 10, 15, 16, 17, 20, 30, 31])
        #expect(paris.busyDays(events, inMonthOf: try date("2027-01-15T12:00")) == [1, 2])
    }

    @Test func updates() throws {
        let events = try [
            event("A", "2026-12-27T14:00", "2026-12-27T15:00"),
            event("Loin", "2027-01-05T14:00", "2027-01-05T15:00"),
        ]
        #expect(Agenda.updates(for: events, from: try date("2026-12-27T12:00"), calendar: paris) == [
            try date("2026-12-27T12:00"), try date("2026-12-27T14:00"), try date("2026-12-27T15:00"),
            try date("2026-12-28T00:00"), try date("2026-12-29T00:00"),
        ])
    }

    @Test func links() throws {
        let link = CalendarLink.widgetLink(for: Date(timeIntervalSinceReferenceDate: 820_000_000))
        #expect(CalendarLink.appleCalendar(from: link)?.absoluteString == "calshow:820000000")
        #expect(WeatherLink.appleWeather(from: link) == nil)
        #expect(CalendarLink.appleCalendar(from: WeatherLink.widgetLink(latitude: 1, longitude: 2)) == nil)
    }
}
