import SwiftUI
import WidgetKit

/// Cadre commun à tous les widgets : marge, fond et apparence choisie.
struct WidgetFrame<Content: View>: View {
    let appearance: Appearance
    var margin: CGFloat = 16
    @ViewBuilder let content: Content
    @Environment(\.colorScheme) private var systemScheme

    var body: some View {
        let scheme = appearance.colorScheme(system: systemScheme)

        content
            .padding(margin)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .environment(\.colorScheme, scheme)
            .containerBackground(for: .widget) {
                Rectangle().fill(Theme.ground).environment(\.colorScheme, scheme)
            }
    }
}
