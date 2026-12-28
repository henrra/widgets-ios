import SwiftUI
import WidgetKit
import WidgetsCore

/// Une entrée : l'état du widget à un moment donné.
struct DayEntry: TimelineEntry {
    let date: Date
}

/// Donne à iOS les entrées à afficher. iOS les dessine à l'avance : le widget ne tourne pas en continu.
struct DayProvider: TimelineProvider {
    func placeholder(in context: Context) -> DayEntry {
        DayEntry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (DayEntry) -> Void) {
        completion(DayEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DayEntry>) -> Void) {
        let now = Date.now
        let midnight = FrenchCalendar().nextMidnight(after: now)
        completion(Timeline(entries: [DayEntry(date: now), DayEntry(date: midnight)], policy: .atEnd))
    }
}

/// Widget provisoire, car une extension doit contenir au moins un widget.
struct DayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DayWidget", provider: DayProvider()) { entry in
            DayView(date: entry.date)
                .containerBackground(for: .widget) {
                    Rectangle().fill(Theme.ground).environment(\.colorScheme, .dark)
                }
                // Sombre par défaut. Le réglage « Apparence » viendra avec l'horloge.
                .environment(\.colorScheme, .dark)
        }
        .configurationDisplayName("Jour (essai)")
        .description("Le jour et le numéro de semaine.")
        .supportedFamilies([.systemSmall])
    }
}
