import SwiftUI
import WidgetKit

/// La liste des widgets proposés par l'app.
@main
struct WidgetsBundle: WidgetBundle {
    var body: some Widget {
        ClockWidget()
        DigitalClockWidget()
        CalendarWidget()
        AgendaWidget()
        RainWidget()
    }
}
