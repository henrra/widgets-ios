import Foundation

/// Ce qu'il faut savoir de la pluie à un moment donné, avec les textes à afficher.
public struct RainOutlook: Equatable, Sendable {
    /// Un intervalle : son début et la pluie tombée, en mm.
    public struct Slot: Equatable, Sendable {
        public let start: Date
        public let amount: Double

        public init(start: Date, amount: Double) {
            self.start = start
            self.amount = amount
        }

        public var isWet: Bool { amount > 0 }
    }

    public let isRaining: Bool
    /// Il pleut, ou il va pleuvoir dans les 30 minutes.
    public let isSoon: Bool
    /// Les secondes avant que la pluie commence ou s'arrête. nil : aucun changement prévu.
    public let wait: TimeInterval?
    /// Les 3 prochaines heures, par quart d'heure.
    public let quarters: [Slot]
    /// Combien de barres couvrent les 30 prochaines minutes.
    public let nearCount: Int

    /// `slots` commence par le quart d'heure en cours.
    public init(slots: [Slot], now: Date) {
        let halfHour = 30.0 * 60
        let isRaining = slots.first?.isWet ?? false
        let wait = slots.first { $0.isWet != isRaining }?.start.timeIntervalSince(now)

        self.isRaining = isRaining
        self.wait = wait
        isSoon = isRaining || wait.map { $0 <= halfHour } ?? false
        quarters = Array(slots.prefix(12))
        nearCount = quarters.count { $0.start.timeIntervalSince(now) <= halfHour }
    }

    /// « Pluie dans », suivi de `duration`.
    public var title: String {
        isRaining ? "Pluie encore" : isSoon ? "Pluie dans" : "Sec encore"
    }

    /// « 20 min », « 1 h 10 », « 8 h » ou « 24 h + ». Arrondi à 5 minutes.
    public var duration: String {
        guard let wait else { return "24 h +" }
        let minutes = max(5, Int((wait / 300).rounded()) * 5)
        if minutes < 60 { return "\(minutes) min" }
        // Au-delà de 6 heures, les minutes n'ont plus de sens.
        if minutes < 360, minutes % 60 != 0 {
            return "\(minutes / 60) h " + String(format: "%02d", minutes % 60)
        }
        return "\(Int((Double(minutes) / 60).rounded())) h"
    }

    public var halfHour: String {
        "D'ici 30 min : " + (isSoon ? "pluie" : "sec")
    }
}
