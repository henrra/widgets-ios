import EventKit
import Observation
import WidgetKit

/// L'autorisation de lire le calendrier. Comme pour la position, seule l'app peut la demander.
@MainActor
@Observable
final class CalendarPermission {
    private(set) var status = EKEventStore.authorizationStatus(for: .event)

    func request() async {
        await Self.ask()
        status = EKEventStore.authorizationStatus(for: .event)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// `nonisolated` : hors du fil principal, car EKEventStore ne peut pas passer d'un fil à l'autre.
    private nonisolated static func ask() async {
        let store = EKEventStore()
        // La réponse est relue dans `status` : l'erreur n'apporte rien de plus.
        _ = try? await store.requestFullAccessToEvents()
    }
}
