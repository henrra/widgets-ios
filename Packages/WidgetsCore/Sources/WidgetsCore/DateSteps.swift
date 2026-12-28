import Foundation

extension Date {
    /// Le début du pas en cours. Avec 900 secondes : le début du quart d'heure.
    func startOfStep(_ seconds: TimeInterval) -> Date {
        Date(timeIntervalSince1970: (timeIntervalSince1970 / seconds).rounded(.down) * seconds)
    }

    /// Les `count` prochains débuts de pas. Avec 300 secondes : 10:15, 10:20, 10:25…
    public func nextSteps(of seconds: TimeInterval, count: Int) -> [Date] {
        let start = startOfStep(seconds)
        return (1...count).map { start.addingTimeInterval(Double($0) * seconds) }
    }
}
