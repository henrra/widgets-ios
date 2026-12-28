import SwiftUI
import WidgetKit
import WidgetsCore

/// Même calendrier de mise à jour que l'horloge à aiguilles : une image par minute.
struct DigitalClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: "DigitalClockWidget",
            intent: AppearanceIntent.self,
            provider: ClockProvider()
        ) { entry in
            DigitalClockWidgetView(entry: entry)
        }
        .configurationDisplayName("Horloge numérique")
        .description("L'heure en grand, et un point par heure de la journée.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

private struct DigitalClockWidgetView: View {
    let entry: ClockEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        StillWidget(appearance: entry.appearance, margin: 20) {
            DigitalClockView(
                time: ClockTime(date: entry.date),
                day: family == .systemMedium ? FrenchCalendar().longDay(of: entry.date) : nil
            )
        }
    }
}
