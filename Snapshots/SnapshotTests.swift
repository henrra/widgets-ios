import SwiftUI
import Testing
import UIKit
import WidgetsCore
// `@testable` donne accès aux types `internal` de l'app, comme `InternalsVisibleTo` en C#.
@testable import Widgets

/// Dessine chaque widget en PNG, en clair et en sombre.
/// `@MainActor` : SwiftUI ne dessine que sur le fil principal.
@MainActor
struct SnapshotTests {
    /// Tailles d'un iPhone de 402 points de large, comme dans reference/images.
    static let small = CGSize(width: 162, height: 162)
    static let medium = CGSize(width: 342, height: 162)

    @Test(arguments: [ColorScheme.light, .dark])
    func clock(scheme: ColorScheme) throws {
        // 10 h 10, comme sur l'image du modèle.
        try save(ClockView(time: ClockTime(hour: 10, minute: 10)), name: "horloge-aiguilles", size: Self.small, scheme: scheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func digitalClock(scheme: ColorScheme) throws {
        func save(_ name: String, _ hour: Int, _ minute: Int, day: String? = nil) throws {
            let view = DigitalClockView(time: ClockTime(hour: hour, minute: minute), day: day)
            let size = day == nil ? Self.small : Self.medium
            try self.save(view, name: "horloge-numerique-\(name)", size: size, margin: 20, scheme: scheme)
        }
        // 22 h 10, comme le modèle, puis des chiffres larges le matin.
        try save("petit", 22, 10)
        try save("petit-matin", 8, 8)
        try save("moyen", 22, 10, day: "Dimanche 27 décembre")
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func calendar(scheme: ColorScheme) throws {
        func save(_ name: String, _ iso: String, _ weather: WeatherStatus, busyDays: Set<Int> = []) throws {
            let view = MonthCalendarView(
                date: try Date(iso, strategy: .iso8601), weather: weather, busyDays: busyDays
            )
            try self.save(view, name: name, size: Self.medium, margin: 20, scheme: scheme)
        }
        func loaded(_ temperature: Int, _ low: Int, _ high: Int, code: Int, city: String) -> WeatherStatus {
            let weather = CurrentWeather(
                temperature: temperature, low: low, high: high, sky: Sky(code: code), isNight: false
            )
            return .loaded(weather, city: city, staleSince: nil)
        }

        // Le jour du modèle, puis les textes les plus longs avec un mois de six semaines, puis sans position.
        try save("calendrier", "2026-12-27T12:00:00Z", loaded(5, 3, 8, code: 3, city: "San Francisco"))
        try save("calendrier-long", "2026-08-15T12:00:00Z",
                 loaded(-10, -12, -10, code: 61, city: "Saint-Germain-en-Laye"))
        try save("calendrier-sans-lieu", "2026-12-27T12:00:00Z", .noLocation)
        // Des points, y compris aujourd'hui, avec des lignes normales puis serrées.
        try save("calendrier-points", "2026-12-27T12:00:00Z", .sample, busyDays: [4, 10, 15, 16, 17, 24, 25, 27, 31])
        try save("calendrier-points-6-semaines", "2026-08-15T12:00:00Z", .sample, busyDays: [1, 6, 14, 15, 16, 22, 31])
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func agenda(scheme: ColorScheme) throws {
        let date = try Date("2026-12-27T12:00:00Z", strategy: .iso8601)
        func event(_ title: String, _ hours: Double, length: Double = 1, allDay: Bool = false) -> CalendarEvent {
            let start = date.addingTimeInterval(hours * 3600)
            return CalendarEvent(title: title, start: start, end: start.addingTimeInterval(length * 3600), isAllDay: allDay)
        }
        func agenda(_ events: [CalendarEvent]) -> Agenda {
            Agenda(events: events, at: date, maxLines: AgendaView.maxLines)
        }
        // Une journée pleine : journée entière, événement en cours, titre trop long.
        let full = [
            event("Anniversaire de Léa", -12, length: 24, allDay: true),
            event("Voyage", -20, length: 30),
            event("Déjeuner", -0.5),
            event("Réunion avec toute l'équipe du projet et le client", 2),
            event("Piscine", 6),
            event("Cinéma", 8),
        ]
        let cases: [(name: String, agenda: Agenda?)] = [
            ("agenda", .sample(at: date)), ("agenda-plein", agenda(full)),
            ("agenda-vide", agenda([])), ("agenda-sans-acces", nil),
        ]
        for (name, agenda) in cases {
            try save(AgendaView(date: date, agenda: agenda), name: name, size: Self.medium, margin: 20, scheme: scheme)
        }
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func rain(scheme: ColorScheme) throws {
        let now = Date(timeIntervalSince1970: 1_798_409_400)
        let cases: [(name: String, status: RainStatus)] = [
            ("pluie", .sample),
            // Sec 1 h 05, puis une bruine : les barres doivent rester petites.
            ("pluie-sec", .sample(amounts: [0, 0, 0, 0, 0, 0.1, 0.2, 0.1, 0, 0, 0, 0], now: now)),
            ("pluie-sans-lieu", .noLocation),
        ]
        for (name, status) in cases {
            try save(RainView(status: status, isWide: false), name: "\(name)-petit", size: Self.small, margin: 20, scheme: scheme)
            try save(RainView(status: status, isWide: true), name: "\(name)-moyen", size: Self.medium, margin: 20, scheme: scheme)
        }
    }

    /// Toutes les icônes : le jour en haut, la nuit en bas.
    @Test(arguments: [ColorScheme.light, .dark])
    func skyIcons(scheme: ColorScheme) throws {
        let icons = VStack(spacing: 24) {
            ForEach([false, true], id: \.self) { isNight in
                HStack(spacing: 14) {
                    ForEach(Sky.Kind.allCases, id: \.self) { SkyIcon(kind: $0, isNight: isNight) }
                }
            }
        }
        try save(icons, name: "icones-meteo", size: Self.medium, scheme: scheme)
    }

    private func save(
        _ view: some View, name: String, size: CGSize, margin: CGFloat = 16, scheme: ColorScheme
    ) throws {
        // Hors d'un widget, iOS n'ajoute ni la marge, ni le fond, ni les coins ronds : on les ajoute ici.
        let framed = view
            .padding(margin)
            .frame(width: size.width, height: size.height)
            .background(Theme.ground, in: .rect(cornerRadius: 24, style: .continuous))
            .environment(\.colorScheme, scheme)
            .environment(\.locale, Locale(identifier: "fr_FR"))

        let renderer = ImageRenderer(content: framed)
        renderer.scale = 3
        let image = try #require(renderer.uiImage)
        #expect(image.size == size)

        // Le workflow fournit ce dossier. xcodebuild transmet TEST_RUNNER_SNAPSHOT_DIR sans son préfixe.
        let folder = try #require(ProcessInfo.processInfo.environment["SNAPSHOT_DIR"])
        let file = URL(filePath: folder).appending(path: "\(name)-\(scheme == .dark ? "sombre" : "clair").png")
        try #require(image.pngData()).write(to: file)
    }
}
