import SwiftUI
import Testing
import UIKit
import WidgetsCore
// `@testable` donne accès aux types `internal` de l'app, comme `InternalsVisibleTo` en C#.
@testable import Widgets

/// Dessine chaque widget en PNG, en clair et en sombre.
/// `@MainActor` : SwiftUI ne dessine que sur le fil principal.
@MainActor
struct SnapshotTests {
    /// Tailles d'un iPhone de 402 points de large, comme dans reference/images.
    static let small = CGSize(width: 162, height: 162)

    @Test(arguments: [ColorScheme.light, .dark])
    func clock(scheme: ColorScheme) throws {
        // 10 h 10, comme sur l'image du modèle.
        try save(ClockView(time: ClockTime(hour: 10, minute: 10)), name: "horloge-aiguilles", size: Self.small, scheme: scheme)
    }

    private func save(_ view: some View, name: String, size: CGSize, scheme: ColorScheme) throws {
        // Hors d'un widget, iOS n'ajoute ni la marge, ni le fond, ni les coins ronds : on les ajoute ici.
        let framed = view
            .padding(16)
            .frame(width: size.width, height: size.height)
            .background(Theme.ground, in: .rect(cornerRadius: 24, style: .continuous))
            .environment(\.colorScheme, scheme)
            .environment(\.locale, Locale(identifier: "fr_FR"))

        let renderer = ImageRenderer(content: framed)
        renderer.scale = 3
        let image = try #require(renderer.uiImage)
        #expect(image.size == size)

        // Le workflow fournit ce dossier. xcodebuild transmet TEST_RUNNER_SNAPSHOT_DIR sans son préfixe.
        let folder = try #require(ProcessInfo.processInfo.environment["SNAPSHOT_DIR"])
        let file = URL(filePath: folder).appending(path: "\(name)-\(scheme == .dark ? "sombre" : "clair").png")
        try #require(image.pngData()).write(to: file)
    }
}
