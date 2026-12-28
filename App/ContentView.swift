import SwiftUI
import WidgetsCore

struct ContentView: View {
    @State private var permission = LocationPermission()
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

            Text("Pour ajouter un widget, touchez longuement l'écran d'accueil, puis « Modifier ».")
                .multilineTextAlignment(.center)
        }
        .padding()
        // Le widget envoie ici le toucher sur la météo.
        .onOpenURL { url in
            if let weather = WeatherLink.appleWeather(from: url) {
                openURL(weather)
            }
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
