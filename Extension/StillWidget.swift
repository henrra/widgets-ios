import AppIntents
import SwiftUI
import WidgetKit

/// Une action vide.
struct NothingIntent: AppIntent {
    static let title: LocalizedStringResource = "Ne rien faire"
    /// Cachée dans l'app Raccourcis.
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        .result()
    }
}

/// Cadre commun : fond, apparence choisie, et toucher sans effet.
/// Sans bouton, toucher un widget ouvre son app. Le bouton couvre donc tout le widget, marges comprises.
struct StillWidget<Content: View>: View {
    let appearance: Appearance
    var margin: CGFloat = 16
    @ViewBuilder let content: Content
    @Environment(\.colorScheme) private var systemScheme

    var body: some View {
        let scheme = appearance.colorScheme(system: systemScheme)

        Button(intent: NothingIntent()) {
            content
                .padding(margin)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(.rect)
        }
        .buttonStyle(StillButtonStyle())
        .environment(\.colorScheme, scheme)
        .containerBackground(for: .widget) {
            Rectangle().fill(Theme.ground).environment(\.colorScheme, scheme)
        }
    }
}

/// Un bouton qui ne change pas d'aspect quand on le touche.
private struct StillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
