import SwiftUI
import WidgetKit
import WidgetsCore

struct AgendaEntry: TimelineEntry {
    let date: Date
    let appearance: Appearance
    let agenda: Agenda?

    /// Sans autorisation, le toucher ouvre notre app, où se trouve le bouton pour la donner.
    var link: URL? { agenda == nil ? nil : CalendarLink.widgetLink(for: date) }
}

struct AgendaProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> AgendaEntry {
        AgendaEntry(date: .now, appearance: .dark, agenda: .sample(at: .now))
    }

    func snapshot(for configuration: AppearanceIntent, in context: Context) async -> AgendaEntry {
        let now = Date.now
        // La galerie montre un exemple, pas les vrais rendez-vous.
        let agenda = context.isPreview ? Agenda.sample(at: now) : makeAgenda(events(from: now), at: now)
        return AgendaEntry(date: now, appearance: configuration.appearance, agenda: agenda)
    }

    func timeline(for configuration: AppearanceIntent, in context: Context) async -> Timeline<AgendaEntry> {
        let now = Date.now
        let events = self.events(from: now)
        let entries = Agenda.updates(for: events ?? [], from: now).map {
            AgendaEntry(date: $0, appearance: configuration.appearance, agenda: makeAgenda(events, at: $0))
        }
        // iOS ne prévient pas le widget d'un nouvel événement : on relit régulièrement.
        return Timeline(entries: entries, policy: .after(now.addingTimeInterval(45 * 60)))
    }

    private func events(from now: Date) -> [CalendarEvent]? {
        EventReader.events(from: now, to: FrenchCalendar().adding(days: 14, to: now))
    }

    private func makeAgenda(_ events: [CalendarEvent]?, at date: Date) -> Agenda? {
        events.map { Agenda(events: $0, at: date, maxLines: AgendaView.maxLines) }
    }
}

struct AgendaWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: "AgendaWidget",
            intent: AppearanceIntent.self,
            provider: AgendaProvider()
        ) { entry in
            WidgetFrame(appearance: entry.appearance, margin: 20) {
                AgendaView(date: entry.date, agenda: entry.agenda)
            }
            .widgetURL(entry.link)
        }
        .configurationDisplayName("Agenda")
        .description("Les prochains événements de votre calendrier.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}
