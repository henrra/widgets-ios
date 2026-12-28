import AppIntents
import SwiftUI

/// Une action vide.
struct NothingIntent: AppIntent {
    static let title: LocalizedStringResource = "Ne rien faire"
    /// Cachée dans l'app Raccourcis.
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        .result()
    }
}

/// Un widget dont le toucher ne fait rien.
/// Sans bouton, toucher un widget ouvre son app. Le bouton couvre donc tout le widget, marges comprises.
struct StillWidget<Content: View>: View {
    let appearance: Appearance
    var margin: CGFloat = 16
    @ViewBuilder let content: Content

    var body: some View {
        WidgetFrame(appearance: appearance, margin: 0) {
            Button(intent: NothingIntent()) {
                content
                    .padding(margin)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(.rect)
            }
            .buttonStyle(StillButtonStyle())
        }
    }
}

/// Un bouton qui ne change pas d'aspect quand on le touche.
private struct StillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
