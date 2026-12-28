import SwiftUI
import WidgetsCore

struct ContentView: View {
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
            MonthCalendarView(date: .now)
                .padding(20)
                .frame(width: 342, height: 162)
                .background(Theme.ground, in: .rect(cornerRadius: 24))
                .environment(\.colorScheme, .dark)
            Text("Pour ajouter un widget, touchez longuement l'écran d'accueil, puis « Modifier ».")
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
