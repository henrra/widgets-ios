import SwiftUI
import WidgetKit
import WidgetsCore

/// Pluie : le verdict, et en grand les barres des 3 prochaines heures.
struct RainView: View {
    let status: RainStatus
    let isWide: Bool

    /// nil sans position ou sans données.
    private var rain: RainOutlook? {
        if case let .loaded(rain, _, _) = status { rain } else { nil }
    }

    private var isSoon: Bool { rain?.isSoon ?? false }

    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    PlaceText(status: status, size: 13)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if !isWide { icon }
                }
                Spacer(minLength: 0)
                verdict
                Spacer(minLength: 0)
                small(rain?.halfHour ?? "D'ici 30 min : –", size: 13)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: isWide ? 112 : nil)

            if isWide {
                RainBars(rain: rain)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(rain.map { "\($0.title) \($0.duration). \($0.halfHour)" } ?? "Pluie, pas de données")
    }

    private var verdict: some View {
        VStack(alignment: .leading, spacing: 2) {
            small(rain?.title ?? "Pluie", size: 15)
            Text(verbatim: rain?.duration ?? "–")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(isSoon ? Theme.accent : Theme.ink)
                .widgetAccentable()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var icon: some View {
        Image(systemName: isSoon ? "umbrella.fill" : rain == nil ? "cloud.rain.fill" : "cloud.fill")
            .font(.system(size: 24))
            .foregroundStyle(isSoon ? Theme.accent : Theme.secondary)
    }

    private func small(_ text: String, size: CGFloat) -> some View {
        Text(verbatim: text).font(.system(size: size)).foregroundStyle(Theme.secondary)
    }
}

/// Une barre par quart d'heure, un point quand c'est sec.
private struct RainBars: View {
    let rain: RainOutlook?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("3 prochaines heures").font(.system(size: 15))
            GeometryReader { geometry in
                bars(in: geometry.size)
            }
            HStack(spacing: 0) {
                Text("Maintenant")
                Spacer(minLength: 0)
                Text(verbatim: endTime)
            }
            .font(.system(size: 13))
        }
        .lineLimit(1)
        .foregroundStyle(Theme.secondary)
    }

    private var endTime: String {
        guard let start = rain?.quarters.first?.start else { return "+ 3 h" }
        return FrenchCalendar().shortTime(of: start.addingTimeInterval(3 * 3600))
    }

    private func bars(in size: CGSize) -> some View {
        // Sans données : douze points gris.
        let amounts = rain?.quarters.map(\.amount) ?? Array(repeating: 0, count: 12)
        let step = size.width / 12
        let width = min(12, step * 0.6)
        // En dessous de 0,6 mm, les barres restent petites : une bruine ne doit pas ressembler à une averse.
        let highest = max(0.6, amounts.max() ?? 0)

        return HStack(alignment: .bottom, spacing: step - width) {
            ForEach(amounts.indices, id: \.self) { index in
                let amount = amounts[index]
                Capsule()
                    .fill(style(isWet: amount > 0, isNear: index < (rain?.nearCount ?? 0)))
                    .frame(width: width, height: amount > 0 ? max(width * 1.6, size.height * amount / highest) : width)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .bottomLeading)
    }

    /// Les 30 prochaines minutes en blanc (prune en clair), puis le dégradé, et gris quand c'est sec.
    /// `AnyShapeStyle` permet de renvoyer des styles de types différents.
    private func style(isWet: Bool, isNear: Bool) -> AnyShapeStyle {
        switch (isNear, isWet) {
        case (true, true): AnyShapeStyle(Theme.ink)
        case (true, false): AnyShapeStyle(Theme.ink.opacity(0.75))
        case (false, true): AnyShapeStyle(RainGradient())
        case (false, false): AnyShapeStyle(Theme.ink.opacity(0.22))
        }
    }
}

/// Dégradé de bas en haut, du violet au rouge, selon le mode clair ou sombre.
private struct RainGradient: ShapeStyle {
    func resolve(in environment: EnvironmentValues) -> LinearGradient {
        LinearGradient(
            colors: [Theme.rainBottom.resolve(in: environment), Theme.rainTop.resolve(in: environment)],
            startPoint: .bottom,
            endPoint: .top
        )
    }
}
