import SwiftUI
import WidgetsCore

struct ContentView: View {
    @State private var permission = LocationPermission()
    @State private var calendar = CalendarPermission()
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 24) {
            // Redessine l'horloge à chaque minute. Possible dans une app, pas dans un widget.
            TimelineView(.everyMinute) { context in
                ClockView(time: ClockTime(date: context.date))
            }
            .padding(16)
            .frame(width: 162, height: 162)
            .background(Theme.ground, in: .rect(cornerRadius: 24))
            .environment(\.colorScheme, .dark)

            location
            events

            Text("Pour ajouter un widget, touchez longuement l'écran d'accueil, puis « Modifier ».")
                .multilineTextAlignment(.center)
        }
        .padding()
        // Les widgets envoient ici le toucher sur la météo ou sur l'agenda.
        .onOpenURL { url in
            if let target = WeatherLink.appleWeather(from: url) ?? CalendarLink.appleCalendar(from: url) {
                openURL(target)
            }
        }
    }

    @ViewBuilder
    private var events: some View {
        switch calendar.status {
        case .notDetermined:
            Button("Autoriser le calendrier pour l'agenda") {
                Task { await calendar.request() }
            }
            .buttonStyle(.borderedProminent)
        case .fullAccess:
            Label("Calendrier autorisé", systemImage: "checkmark.circle.fill")
        default:
            Text("Le calendrier est refusé. Pour voir vos événements, autorisez l'accès complet dans Réglages.")
                .multilineTextAlignment(.center)
        }
    }

    @ViewBuilder
    private var location: some View {
        switch permission.status {
        case .notDetermined:
            Button("Autoriser la position pour la météo") { permission.request() }
                .buttonStyle(.borderedProminent)
        case .authorizedWhenInUse, .authorizedAlways:
            Label("Position autorisée", systemImage: "checkmark.circle.fill")
        default:
            Text("La position est refusée. Pour avoir la météo, autorisez-la dans Réglages.")
                .multilineTextAlignment(.center)
        }
    }
}
