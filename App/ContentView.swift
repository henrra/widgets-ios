import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 24) {
            DayView(date: .now)
                .padding(24)
                .background(Theme.ground, in: .rect(cornerRadius: 24))
                .environment(\.colorScheme, .dark)
            Text("Pour ajouter un widget, touchez longuement l'écran d'accueil, puis « Modifier ».")
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
