import SwiftUI
import WidgetKit
import WidgetsCore

/// Une entrée : l'état du widget à un moment donné.
struct ClockEntry: TimelineEntry {
    let date: Date
    let appearance: Appearance
}

/// Donne à iOS les images à afficher, une par minute. iOS les dessine à l'avance.
struct ClockProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: .now, appearance: .dark)
    }

    func snapshot(for configuration: AppearanceIntent, in context: Context) async -> ClockEntry {
        ClockEntry(date: .now, appearance: configuration.appearance)
    }

    func timeline(for configuration: AppearanceIntent, in context: Context) async -> Timeline<ClockEntry> {
        let now = Date.now
        let entries = ClockTime.minutes(from: now, count: 60).map {
            ClockEntry(date: $0, appearance: configuration.appearance)
        }
        // On demande la suite 15 minutes avant la fin : iOS peut répondre en retard, et l'horloge s'arrêterait.
        return Timeline(entries: entries, policy: .after(now.addingTimeInterval(45 * 60)))
    }
}

struct ClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: "ClockWidget",
            intent: AppearanceIntent.self,
            provider: ClockProvider()
        ) { entry in
            StillWidget(appearance: entry.appearance) {
                ClockView(time: ClockTime(date: entry.date))
            }
        }
        .configurationDisplayName("Horloge à aiguilles")
        .description("L'heure, avec deux aiguilles.")
        .supportedFamilies([.systemSmall])
        // Les marges sont dans StillWidget, pour que le bouton les couvre aussi.
        .contentMarginsDisabled()
    }
}
