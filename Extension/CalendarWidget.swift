import SwiftUI
import WidgetKit
import WidgetsCore

struct CalendarEntry: TimelineEntry {
    let date: Date
    let appearance: Appearance
}

/// Sans météo, l'image ne change qu'à minuit.
struct CalendarProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CalendarEntry {
        CalendarEntry(date: .now, appearance: .dark)
    }

    func snapshot(for configuration: AppearanceIntent, in context: Context) async -> CalendarEntry {
        CalendarEntry(date: .now, appearance: configuration.appearance)
    }

    func timeline(for configuration: AppearanceIntent, in context: Context) async -> Timeline<CalendarEntry> {
        let now = Date.now
        // Trois nuits d'avance, au cas où iOS tarde à redemander la suite.
        let midnights = FrenchCalendar().midnights(after: now, count: 3)
        let entries = ([now] + midnights).map {
            CalendarEntry(date: $0, appearance: configuration.appearance)
        }
        return Timeline(entries: entries, policy: .after(midnights[0]))
    }
}

struct CalendarWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: "CalendarWidget",
            intent: AppearanceIntent.self,
            provider: CalendarProvider()
        ) { entry in
            StillWidget(appearance: entry.appearance, margin: 20) {
                MonthCalendarView(date: entry.date)
            }
        }
        .configurationDisplayName("Calendrier du mois")
        .description("Le jour et le mois, avec les numéros de semaine.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}
