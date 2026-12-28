import CoreLocation

/// Demande une fois la position à l'iPhone.
/// CoreLocation répond par un delegate (des méthodes de rappel) ; la « continuation »
/// le transforme en `await`, comme TaskCompletionSource en C#.
@MainActor
final class LocationReader: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation?, Never>?

    var isAuthorized: Bool { manager.isAuthorizedForWidgetUpdates }

    /// nil si iOS ne donne pas la position, par exemple quand le widget n'a pas été vu depuis un moment.
    func current() async -> CLLocation? {
        if let last = manager.location, last.timestamp.timeIntervalSinceNow > -600 {
            return last
        }
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            manager.requestLocation()
        }
    }

    private func finish(_ location: CLLocation?) {
        // Une continuation ne doit servir qu'une seule fois.
        continuation?.resume(returning: location)
        continuation = nil
    }

    // iOS appelle ces méthodes sur le fil principal, car le manager y a été créé.
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let location = locations.last
        MainActor.assumeIsolated { finish(location) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        MainActor.assumeIsolated { finish(nil) }
    }
}
