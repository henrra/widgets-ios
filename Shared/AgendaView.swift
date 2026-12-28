import SwiftUI
import WidgetKit
import WidgetsCore

/// Le jour à gauche, les prochains événements à droite.
struct AgendaView: View {
    /// Autant de lignes que la hauteur d'un rectangle le permet.
    /// `nonisolated` : une constante, lisible aussi hors du fil principal.
    nonisolated static let maxLines = 5

    let date: Date
    /// nil sans autorisation.
    let agenda: Agenda?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: FrenchCalendar().shortDay(of: date))
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .widgetAccentable()
                    .frame(height: 35)
                Spacer(minLength: 0)
                Text(verbatim: agenda?.todayText ?? "Sans accès")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.secondary)
            }
            .minimumScaleFactor(0.7)
            .frame(width: 86, alignment: .leading)

            events.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .lineLimit(1)
    }

    @ViewBuilder
    private var events: some View {
        if let agenda, !agenda.lines.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                // Deux lignes peuvent être identiques : on les identifie par leur position.
                ForEach(agenda.lines.indices, id: \.self) { index in
                    line(agenda.lines[index]).frame(height: 24.4)
                }
            }
        } else {
            Text(verbatim: agenda == nil ? "Ouvrez l'app pour autoriser le calendrier." : "Rien de prévu")
                .font(.system(size: 15))
                .foregroundStyle(Theme.secondary)
                .lineLimit(3)
                .frame(minHeight: 35)
        }
    }

    @ViewBuilder
    private func line(_ line: Agenda.Line) -> some View {
        switch line {
        case .day(let name):
            Text(verbatim: name)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.hourHand)
        case let .event(time, title, isNow):
            HStack(spacing: 8) {
                Text(verbatim: time)
                    .font(.system(size: 13, weight: isNow ? .bold : .regular).monospacedDigit())
                    .foregroundStyle(isNow ? Theme.accent : Theme.secondary)
                    .minimumScaleFactor(0.7)
                    .frame(width: 50, alignment: .leading)
                Text(verbatim: title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Theme.ink)
                    // iOS masque le titre quand l'iPhone est verrouillé.
                    .privacySensitive()
            }
        }
    }
}
