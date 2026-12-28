import SwiftUI
import WidgetsCore

/// La météo sous le jour : icône et température, extrêmes, ville.
struct WeatherView: View {
    let status: WeatherStatus

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            switch status {
            case .noLocation:
                small(Text("Sans lieu"))
            case .unavailable:
                small(Text("En attente"))
            case let .loaded(weather, city, staleSince):
                HStack(spacing: 6) {
                    if let sky = weather.sky {
                        SkyIcon(kind: sky.kind, isNight: weather.isNight)
                    }
                    // Espace insécable entre le nombre et l'unité.
                    Text(verbatim: "\(weather.temperature)\u{00A0}°C")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                }
                small(Text(verbatim: "↓\(weather.low)° ↑\(weather.high)°"))
                if let staleSince {
                    // Météo ancienne : on montre son âge. iOS met ce texte à jour lui-même.
                    small(Text(staleSince, style: .relative))
                } else {
                    small(Text(verbatim: city ?? "Ici"))
                }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func small(_ text: Text) -> some View {
        text.font(.system(size: 15)).foregroundStyle(Theme.secondary)
    }
}

/// L'icône du ciel, avec les symboles d'Apple (SF Symbols).
struct SkyIcon: View {
    let kind: Sky.Kind
    let isNight: Bool

    var body: some View {
        Image(systemName: symbol)
            .symbolRenderingMode(.palette)
            // En palette, chaque couche du symbole reçoit sa couleur, dans l'ordre.
            .foregroundStyle(colors.0, colors.1)
            .font(.system(size: 18))
            .frame(width: 24)
    }

    private var symbol: String {
        switch kind {
        case .clear: isNight ? "moon.fill" : "sun.max.fill"
        case .partly: isNight ? "cloud.moon.fill" : "cloud.sun.fill"
        case .cloud: "cloud.fill"
        case .fog: "cloud.fog.fill"
        case .drizzle: "cloud.drizzle.fill"
        case .rain: "cloud.rain.fill"
        case .snow: "cloud.snow.fill"
        case .storm: "cloud.bolt.fill"
        }
    }

    private var colors: (ThemeColor, ThemeColor) {
        switch kind {
        case .clear: (Theme.sun, Theme.sun)
        case .partly, .storm: (Theme.cloud, Theme.sun)
        case .drizzle, .rain: (Theme.cloud, Theme.accent)
        case .cloud, .fog, .snow: (Theme.cloud, Theme.cloud)
        }
    }
}
