import SwiftUI
import WidgetKit
import WidgetsCore

struct CalendarEntry: TimelineEntry {
    let date: Date
    let appearance: Appearance
    let weather: WeatherStatus
    /// nil tant qu'il n'y a pas de météo.
    var weatherLink: URL?
}

struct CalendarProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CalendarEntry {
        CalendarEntry(date: .now, appearance: .dark, weather: .sample)
    }

    func snapshot(for configuration: AppearanceIntent, in context: Context) async -> CalendarEntry {
        // Dans la galerie de widgets, iOS veut une image tout de suite.
        if context.isPreview {
            return CalendarEntry(date: .now, appearance: configuration.appearance, weather: .sample)
        }
        let weather = await ForecastLoader<WeatherForecast>.load()
        return entry(for: .now, weather: weather, appearance: configuration.appearance)
    }

    func timeline(for configuration: AppearanceIntent, in context: Context) async -> Timeline<CalendarEntry> {
        let weather = await ForecastLoader<WeatherForecast>.load()
        let now = Date.now
        // La température suit la prévision heure par heure, le jour change à minuit.
        let dates = FrenchCalendar().hoursAndMidnights(from: now, hours: 12, midnights: 3)
        return Timeline(
            entries: dates.map { entry(for: $0, weather: weather, appearance: configuration.appearance) },
            policy: .after(now.addingTimeInterval(45 * 60))
        )
    }

    private func entry(
        for date: Date, weather: ForecastLoader<WeatherForecast>.Result, appearance: Appearance
    ) -> CalendarEntry {
        CalendarEntry(
            date: date, appearance: appearance, weather: weather.status(at: date), weatherLink: weather.weatherLink
        )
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
                MonthCalendarView(date: entry.date, weather: entry.weather)
            }
            // Zone invisible posée sur la météo, au-dessus du bouton sans effet.
            .overlay(alignment: .bottomLeading) {
                if let link = entry.weatherLink {
                    Link(destination: link) {
                        Color.clear.contentShape(.rect)
                    }
                    .frame(width: 20 + MonthCalendarView.sideWidth, height: 100)
                    .accessibilityLabel("Ouvrir Météo")
                }
            }
        }
        .configurationDisplayName("Calendrier du mois")
        .description("Le jour, la météo et le mois, avec les numéros de semaine.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}
