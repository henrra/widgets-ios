import CoreLocation
import Observation
import WidgetKit

/// L'autorisation de position. Seule l'app peut la demander, pas le widget.
/// `@Observable` prévient SwiftUI des changements, comme INotifyPropertyChanged.
@MainActor
@Observable
final class LocationPermission: NSObject, CLLocationManagerDelegate {
    private(set) var status: CLAuthorizationStatus = .notDetermined
    private let manager = CLLocationManager()

    override init() {
        super.init()
        // iOS appelle aussitôt la méthode ci-dessous avec l'état actuel.
        manager.delegate = self
    }

    func request() {
        manager.requestWhenInUseAuthorization()
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        MainActor.assumeIsolated {
            self.status = status
            WidgetCenter.shared.reloadTimelines(ofKind: "CalendarWidget")
        }
    }
}
