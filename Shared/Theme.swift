import SwiftUI

/// Une couleur qui change selon le mode clair ou sombre.
/// `ShapeStyle` est le protocole (l'interface, en C#) de tout ce qui peut remplir un texte ou une forme.
struct ThemeColor: ShapeStyle {
    let light: Color
    let dark: Color

    init(light: UInt32, dark: UInt32) {
        self.light = Color(hex: light)
        self.dark = Color(hex: dark)
    }

    /// SwiftUI appelle cette méthode au moment de dessiner.
    func resolve(in environment: EnvironmentValues) -> Color {
        environment.colorScheme == .dark ? dark : light
    }
}

/// Les couleurs communes aux widgets. Le tableau complet est dans CLAUDE.md.
enum Theme {
    static let ground = ThemeColor(light: 0xFBF7F4, dark: 0x121214)
    static let ink = ThemeColor(light: 0x2B0A4A, dark: 0xFFFFFF)
    static let secondary = ThemeColor(light: 0x7A3E9D, dark: 0xCDB5EE)
    static let accent = ThemeColor(light: 0xD6006C, dark: 0xFF5CA0)
    static let hourHand = ThemeColor(light: 0x8A2BFF, dark: 0xA66EFF)
    static let minuteHand = ThemeColor(light: 0xE8104F, dark: 0xFF4868)
    static let cloud = ThemeColor(light: 0x8A2BFF, dark: 0xB07CFF)
    static let sun = ThemeColor(light: 0xE07000, dark: 0xFFD15C)
    static let rainBottom = ThemeColor(light: 0x8A2BFF, dark: 0xA66EFF)
    static let rainTop = ThemeColor(light: 0xF01446, dark: 0xFF4868)

    /// Couleur d'une heure de la journée : du violet (0 h) au rouge (23 h), en passant par le rose.
    static func hour(_ hour: Int) -> ThemeColor {
        let position = Double(hour) / 23
        return ThemeColor(
            light: blend([0x8A2BFF, 0xD60096, 0xF01446], at: position),
            dark: blend([0xA66EFF, 0xFF50B9, 0xFF4868], at: position)
        )
    }

    /// Mélange trois couleurs : la première à 0, la deuxième à 0,5, la troisième à 1.
    private static func blend(_ stops: [UInt32], at position: Double) -> UInt32 {
        let index = position < 0.5 ? 0 : 1
        let share = position * 2 - Double(index)
        // Rouge, vert et bleu sont mélangés séparément.
        return [16, 8, 0].reduce(UInt32(0)) { result, shift in
            let from = Double(stops[index] >> shift & 0xFF)
            let to = Double(stops[index + 1] >> shift & 0xFF)
            return result | UInt32((from + (to - from) * share).rounded()) << shift
        }
    }

    /// Pastille du jour, identique en clair et en sombre.
    static let today = LinearGradient(
        colors: [Color(hex: 0x8A2BFF), Color(hex: 0xE0104F)],
        startPoint: .leading,
        endPoint: .trailing
    )
}

extension Color {
    /// Exemple : `Color(hex: 0x121214)`.
    init(hex: UInt32) {
        self.init(
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
