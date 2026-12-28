import SwiftUI
import WidgetsCore

/// La ville, ou la raison pour laquelle il n'y a pas de données.
/// `<Value>` : la même vue sert à la météo et à la pluie.
struct PlaceText<Value: Equatable & Sendable>: View {
    let status: ForecastStatus<Value>
    let size: CGFloat

    var body: some View {
        text.font(.system(size: size)).foregroundStyle(Theme.secondary)
    }

    private var text: Text {
        switch status {
        case .noLocation: Text("Sans lieu")
        case .unavailable: Text("En attente")
        // Prévision ancienne : on montre son âge. iOS met ce texte à jour lui-même.
        case let .loaded(_, _, staleSince?): Text(staleSince, style: .relative)
        case let .loaded(_, city, nil): Text(verbatim: city ?? "Ici")
        }
    }
}
