import Foundation

/// L'heure affichée par une horloge, à la minute près.
public struct ClockTime: Equatable, Sendable {
    public let hour: Int
    public let minute: Int

    public init(hour: Int, minute: Int) {
        self.hour = hour
        self.minute = minute
    }

    public init(date: Date, timeZone: TimeZone = .current) {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = timeZone
        self.init(
            hour: calendar.component(.hour, from: date),
            minute: calendar.component(.minute, from: date)
        )
    }

    /// Lu par VoiceOver : « 9 h 05 ».
    public var spokenText: String {
        "\(hour) h " + String(format: "%02d", minute)
    }

    /// Angle de l'aiguille des heures, en degrés : 0 en haut, sens horaire.
    public var hourAngle: Double {
        (Double(hour % 12) + Double(minute) / 60) * 30
    }

    /// Angle de l'aiguille des minutes, en degrés.
    public var minuteAngle: Double {
        Double(minute) * 6
    }

    /// `date`, puis le début de chacune des `count` minutes suivantes.
    public static func minutes(from date: Date, count: Int) -> [Date] {
        [date] + date.nextSteps(of: 60, count: count)
    }
}
