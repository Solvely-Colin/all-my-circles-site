import Foundation
import SwiftData

@Model
final class EncounterDraft {
    @Attribute(.unique) var id: UUID
    var occurredAt: Date?
    var locationName: String
    var eventName: String
    var notes: String
    var confidenceScore: Double?

    var contactDraft: ContactDraft?

    init(
        id: UUID = UUID(),
        occurredAt: Date? = nil,
        locationName: String = "",
        eventName: String = "",
        notes: String = "",
        confidenceScore: Double? = nil,
        contactDraft: ContactDraft? = nil
    ) {
        self.id = id
        self.occurredAt = occurredAt
        self.locationName = locationName
        self.eventName = eventName
        self.notes = notes
        self.confidenceScore = confidenceScore
        self.contactDraft = contactDraft
    }

    var trimmedLocationName: String { locationName.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedEventName: String { eventName.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedNotes: String { notes.trimmingCharacters(in: .whitespacesAndNewlines) }

    var hasMeaningfulContext: Bool {
        occurredAt != nil || !trimmedLocationName.isEmpty || !trimmedEventName.isEmpty || !trimmedNotes.isEmpty
    }
}
