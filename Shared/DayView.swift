import SwiftUI
import WidgetsCore

/// Vue provisoire : elle sert à vérifier la chaîne de compilation. L'horloge la remplacera à l'étape 3.
struct DayView: View {
    let date: Date
    private let calendar = FrenchCalendar()

    init(date: Date) {
        self.date = date
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(calendar.shortDay(of: date))
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(Theme.ink)
            Text("Semaine \(calendar.weekNumber(of: date))")
                .font(.system(size: 15))
                .foregroundStyle(Theme.secondary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}
