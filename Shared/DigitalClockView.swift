import SwiftUI
import UIKit
import WidgetKit
import WidgetsCore

/// Horloge numérique. En petit : 12 points au-dessus et 12 en dessous.
/// En grand, avec `day` : la date au-dessus et les 24 points en dessous.
struct DigitalClockView: View {
    let time: ClockTime
    var day: String?

    var body: some View {
        VStack(spacing: 0) {
            if let day {
                Text(verbatim: day)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            } else {
                HourDots(hours: 0..<12, now: time.hour)
            }
            BigTime(time: time, maxSize: day == nil ? 84 : 76)
            HourDots(hours: day == nil ? 12..<24 : 0..<24, now: time.hour)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([time.spokenText, day].compactMap { $0 }.joined(separator: ", "))
    }
}

/// L'heure sur une seule ligne, aussi grande que la largeur le permet.
private struct BigTime: View {
    let time: ClockTime
    let maxSize: CGFloat

    // Toutes les mesures sont des fractions de la taille de police.
    private static let dot: CGFloat = 0.125
    private static let colonMargin: CGFloat = 0.05
    /// Largeur de l'heure pour une police de taille 1.
    private static let unitWidth: CGFloat = {
        let font = UIFont.systemFont(ofSize: 100, weight: .bold, width: .compressed)
        let twoDigits = ("00" as NSString).size(withAttributes: [.font: font]).width / 100
        return 2 * twoDigits + dot + 2 * colonMargin
    }()
    /// Hauteur des chiffres pour une police de taille 1.
    private static let digitHeight = UIFont.systemFont(ofSize: 100, weight: .bold, width: .compressed).capHeight / 100

    var body: some View {
        GeometryReader { geometry in
            // 2 % de marge : une police agrandie n'est pas exactement proportionnelle.
            let size = min(maxSize, geometry.size.width / Self.unitWidth * 0.98)

            HStack(alignment: .firstTextBaseline, spacing: 0) {
                digits(time.hour)
                colon(size)
                digits(time.minute)
            }
            .font(.system(size: size, weight: .bold).width(.compressed))
            // Tous les chiffres ont la même largeur : l'heure ne bouge pas d'une minute à l'autre.
            .monospacedDigit()
            .fixedSize()
            .foregroundStyle(Theme.ink)
            .widgetAccentable()
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    private func digits(_ value: Int) -> Text {
        Text(verbatim: value < 10 ? "0\(value)" : "\(value)")
    }

    /// Le « : » du texte est posé trop bas. On le dessine donc, centré sur la hauteur des chiffres.
    private func colon(_ size: CGFloat) -> some View {
        // Calculé ici, car la fonction de `alignmentGuide` peut tourner hors du fil principal.
        let halfDigit = size * Self.digitHeight / 2

        return VStack(spacing: size * 0.22) {
            Circle().frame(width: size * Self.dot, height: size * Self.dot)
            Circle().frame(width: size * Self.dot, height: size * Self.dot)
        }
        .padding(.horizontal, size * Self.colonMargin)
        // La ligne de base est sous le centre, à une demi-hauteur de chiffre.
        .alignmentGuide(.firstTextBaseline) { $0.height / 2 + halfDigit }
    }
}

/// Un point par heure : passées en dégradé doux, l'heure actuelle en vif, à venir en gris.
private struct HourDots: View {
    let hours: Range<Int>
    let now: Int

    var body: some View {
        GeometryReader { geometry in
            let count = CGFloat(hours.count)
            let diameter = geometry.size.width / (count + (count - 1) * 0.45)

            HStack(spacing: diameter * 0.45) {
                ForEach(hours, id: \.self) { hour in
                    Circle()
                        .fill(style(hour))
                        .widgetAccentable(hour == now)
                }
            }
        }
        // Même proportion que la rangée : la hauteur suit la largeur.
        .aspectRatio(CGFloat(hours.count) + CGFloat(hours.count - 1) * 0.45, contentMode: .fit)
    }

    private func style(_ hour: Int) -> AnyShapeStyle {
        if hour > now { return AnyShapeStyle(Theme.ink.opacity(0.2)) }
        let color = Theme.hour(hour)
        return hour == now ? AnyShapeStyle(color) : AnyShapeStyle(color.opacity(0.6))
    }
}
