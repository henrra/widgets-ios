import SwiftUI
import WidgetKit
import WidgetsCore

/// Horloge à aiguilles : 12, 3, 6 et 9, huit traits, deux aiguilles.
/// Les longueurs sont des fractions du diamètre, reprises du modèle.
struct ClockView: View {
    let time: ClockTime

    private static let numberSize: CGFloat = 15
    private static let tickAngles: [Double] = [30, 60, 120, 150, 210, 240, 300, 330]

    var body: some View {
        // GeometryReader donne la place disponible.
        GeometryReader { geometry in
            dial(diameter: min(geometry.size.width, geometry.size.height))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(time.hour) h \(time.minute.formatted(.number.precision(.integerLength(2))))")
    }

    private func dial(diameter: CGFloat) -> some View {
        let numberRadius = diameter / 2 - Self.numberSize * 0.8

        return ZStack {
            ForEach(Self.tickAngles, id: \.self) { angle in
                Spoke(angle: angle, from: 0.41, to: 0.46)
                    .stroke(Theme.hourHand.opacity(0.6), style: round(diameter * 0.022))
            }

            number("12").fontWeight(.bold).foregroundStyle(Theme.ink).offset(y: -numberRadius)
            number("3").foregroundStyle(Theme.secondary).offset(x: numberRadius)
            number("6").foregroundStyle(Theme.secondary).offset(y: numberRadius)
            number("9").foregroundStyle(Theme.secondary).offset(x: -numberRadius)

            // `widgetAccentable` : en mode teinté, les aiguilles prennent la teinte et se détachent du cadran.
            Spoke(angle: time.hourAngle, from: 0, to: 0.2)
                .stroke(Theme.hourHand, style: round(diameter * 0.06))
                .widgetAccentable()
            Spoke(angle: time.minuteAngle, from: 0, to: 0.31)
                .stroke(Theme.minuteHand, style: round(diameter * 0.04))
                .widgetAccentable()
        }
        .frame(width: diameter, height: diameter)
    }

    private func number(_ text: String) -> Text {
        Text(verbatim: text).font(.system(size: Self.numberSize, weight: .semibold))
    }

    private func round(_ width: CGFloat) -> StrokeStyle {
        StrokeStyle(lineWidth: width, lineCap: .round)
    }
}

/// Un trait qui part du centre vers le bord, comme un rayon de roue.
private struct Spoke: Shape {
    let angle: Double
    let from: CGFloat
    let to: CGFloat

    func path(in rect: CGRect) -> Path {
        let radians = angle * .pi / 180
        func point(_ distance: CGFloat) -> CGPoint {
            CGPoint(
                x: rect.midX + rect.width * distance * sin(radians),
                y: rect.midY - rect.height * distance * cos(radians)
            )
        }
        return Path { path in
            path.move(to: point(from))
            path.addLine(to: point(to))
        }
    }
}
