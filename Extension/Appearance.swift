import AppIntents
import SwiftUI

/// Réglage « Apparence », commun aux widgets. `AppEnum` permet à iOS d'afficher la liste des choix.
enum Appearance: String, AppEnum {
    case automatic, dark, light

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Apparence"
    static let caseDisplayRepresentations: [Appearance: DisplayRepresentation] = [
        .automatic: "Automatique",
        .dark: "Sombre",
        .light: "Clair",
    ]

    /// Le mode à utiliser. Automatique garde celui de l'iPhone.
    func colorScheme(system: ColorScheme) -> ColorScheme {
        switch self {
        case .automatic: system
        case .dark: .dark
        case .light: .light
        }
    }
}

/// Les réglages affichés par « Modifier le widget ».
struct AppearanceIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Apparence"

    @Parameter(title: "Apparence", default: .dark)
    var appearance: Appearance
}
