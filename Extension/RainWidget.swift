import SwiftUI
import WidgetKit
import WidgetsCore

struct RainEntry: TimelineEntry {
    let date: Date
    let appearance: Appearance
    let rain: RainStatus
    var weatherLink: URL?
}

struct RainProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> RainEntry {
        RainEntry(date: .now, appearance: .dark, rain: .sample)
    }

    func snapshot(for configuration: AppearanceIntent, in context: Context) async -> RainEntry {
        // Dans la galerie de widgets, iOS veut une image tout de suite.
        if context.isPreview {
            return RainEntry(date: .now, appearance: configuration.appearance, rain: .sample)
        }
        let rain = await ForecastLoader<RainForecast>.load()
        return entry(for: .now, rain: rain, appearance: configuration.appearance)
    }

    func timeline(for configuration: AppearanceIntent, in context: Context) async -> Timeline<RainEntry> {
        let rain = await ForecastLoader<RainForecast>.load()
        let now = Date.now
        // Le compte à rebours avance toutes les 5 minutes, sans nouveau chargement, pendant 3 heures.
        let dates = [now] + now.nextSteps(of: 300, count: 36)
        return Timeline(
            entries: dates.map { entry(for: $0, rain: rain, appearance: configuration.appearance) },
            policy: .after(now.addingTimeInterval(30 * 60))
        )
    }

    private func entry(
        for date: Date, rain: ForecastLoader<RainForecast>.Result, appearance: Appearance
    ) -> RainEntry {
        RainEntry(date: date, appearance: appearance, rain: rain.status(at: date), weatherLink: rain.weatherLink)
    }
}

struct RainWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: "RainWidget",
            intent: AppearanceIntent.self,
            provider: RainProvider()
        ) { entry in
            RainWidgetView(entry: entry)
        }
        .configurationDisplayName("Pluie")
        .description("La pluie des 30 prochaines minutes et des 3 prochaines heures.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

private struct RainWidgetView: View {
    let entry: RainEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        WidgetFrame(appearance: entry.appearance, margin: 20) {
            RainView(status: entry.rain, isWide: family == .systemMedium)
        }
        // Toucher le widget ouvre Météo d'Apple, en passant par l'app.
        .widgetURL(entry.weatherLink)
    }
}
