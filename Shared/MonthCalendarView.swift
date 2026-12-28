import SwiftUI
import WidgetKit
import WidgetsCore

/// Calendrier du mois : le jour et la météo à gauche, le mois et les numéros de semaine à droite.
struct MonthCalendarView: View {
    static let sideWidth: CGFloat = 86

    let date: Date
    let weather: WeatherStatus
    /// Les jours qui ont au moins un événement.
    let busyDays: Set<Int>
    private let calendar = FrenchCalendar()

    init(date: Date, weather: WeatherStatus, busyDays: Set<Int> = []) {
        self.date = date
        self.weather = weather
        self.busyDays = busyDays
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(calendar.shortDay(of: date))
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .widgetAccentable()
                    .frame(height: 35)
                Spacer(minLength: 0)
                WeatherView(status: weather)
            }
            .frame(width: Self.sideWidth, alignment: .leading)
            MonthGridView(month: calendar.month(containing: date), busyDays: busyDays)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenText)
    }

    private var spokenText: String {
        var parts = [calendar.shortDay(of: date), "semaine \(calendar.weekNumber(of: date))"]
        if case let .loaded(weather, city, _) = weather {
            parts += [weather.sky?.name, "\(weather.temperature) degrés", city].compactMap { $0 }
        }
        return parts.joined(separator: ", ")
    }
}

/// Une ligne de titres, puis une ligne par semaine.
private struct MonthGridView: View {
    let month: MonthGrid
    let busyDays: Set<Int>
    @Environment(\.widgetRenderingMode) private var renderingMode

    private static let weekColumnWidth: CGFloat = 30
    private static let dayNames = ["L", "M", "M", "J", "V", "S", "D"]

    var body: some View {
        GeometryReader { geometry in
            let cell = CGSize(
                width: (geometry.size.width - Self.weekColumnWidth) / 7,
                // Un mois a 4, 5 ou 6 semaines : les lignes se serrent s'il le faut.
                height: min(20.3, geometry.size.height / CGFloat(month.weeks.count + 1))
            )
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 0) {
                    weekColumn("Sem", height: cell.height)
                    // Deux jours s'appellent « M » : on identifie donc les colonnes par leur position.
                    ForEach(0..<7, id: \.self) { column in
                        Text(verbatim: Self.dayNames[column]).frame(width: cell.width, height: cell.height)
                    }
                }
                .foregroundStyle(Theme.secondary)

                ForEach(month.weeks, id: \.number) { week in
                    row(week, cell: cell)
                }
            }
        }
        .font(.system(size: 13))
        .lineLimit(1)
    }

    private func row(_ week: MonthGrid.Week, cell: CGSize) -> some View {
        let isCurrent = week.days.contains(month.today)

        return HStack(spacing: 0) {
            weekColumn("\(week.number)", height: cell.height)
                .fontWeight(isCurrent ? .bold : .regular)
                .foregroundStyle(isCurrent ? Theme.accent : Theme.secondary)
            ForEach(0..<7, id: \.self) { column in
                day(week.days[column], cell: cell)
                    .frame(width: cell.width, height: cell.height)
                    .overlay(alignment: .bottom) { eventDot(week.days[column]) }
            }
        }
    }

    private func weekColumn(_ text: String, height: CGFloat) -> some View {
        Text(verbatim: text).frame(width: Self.weekColumnWidth, height: height, alignment: .leading)
    }

    /// Un point sous les jours occupés. Blanc et un peu plus haut dans la pastille du jour.
    @ViewBuilder
    private func eventDot(_ number: Int?) -> some View {
        if let number, busyDays.contains(number) {
            let isToday = number == month.today
            Circle()
                .fill(isToday ? AnyShapeStyle(.white) : AnyShapeStyle(Theme.accent))
                .frame(width: isToday ? 2.5 : 3, height: isToday ? 2.5 : 3)
                // Hors de la pastille, le point descend un peu vers l'espace entre deux lignes.
                .offset(y: isToday ? -0.75 : 1)
                .widgetAccentable()
        }
    }

    @ViewBuilder
    private func day(_ number: Int?, cell: CGSize) -> some View {
        if let number {
            if number == month.today {
                Text(verbatim: "\(number)")
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    // Avec un point, le chiffre monte un peu pour lui laisser la place.
                    .offset(y: busyDays.contains(number) ? -1.5 : 0)
                    .background {
                        Capsule()
                            .fill(Theme.today)
                            // En mode teinté ou transparent, tout devient blanc : la pastille doit laisser voir le chiffre.
                            .opacity(renderingMode == .fullColor ? 1 : 0.3)
                            .frame(
                                width: min(cell.width, cell.height * 1.4),
                                height: min(cell.height - 1, cell.width * 0.76)
                            )
                    }
            } else {
                Text(verbatim: "\(number)").fontWeight(.medium).foregroundStyle(Theme.ink)
            }
        } else {
            Color.clear
        }
    }
}
