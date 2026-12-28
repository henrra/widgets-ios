import SwiftUI
import Testing
import UIKit
// `@testable` donne accès aux types `internal` de l'app, comme `InternalsVisibleTo` en C#.
@testable import Widgets

/// Dessine chaque widget en PNG, en clair et en sombre.
/// `@MainActor` : SwiftUI ne dessine que sur le fil principal.
@MainActor
struct SnapshotTests {
    /// Tailles d'un iPhone de 402 points de large, comme dans reference/images.
    static let small = CGSize(width: 162, height: 162)

    /// Une date fixe, pour comparer les images d'un lancement à l'autre.
    let date: Date

    init() throws {
        date = try Date("2026-12-27T12:00:00Z", strategy: .iso8601)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func day(scheme: ColorScheme) throws {
        try save(DayView(date: date), name: "jour-petit", size: Self.small, scheme: scheme)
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
