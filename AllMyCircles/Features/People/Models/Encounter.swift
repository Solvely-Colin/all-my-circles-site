import Foundation
import SwiftData

@Model
final class Encounter {
    @Attribute(.unique) var id: UUID
    var occurredAt: Date?
    var locationName: String
    var eventName: String
    var notes: String
    var contact: Contact?

    init(
        id: UUID = UUID(),
        occurredAt: Date? = nil,
        locationName: String = "",
        eventName: String = "",
        notes: String = "",
        contact: Contact? = nil
    ) {
        self.id = id
        self.occurredAt = occurredAt
        self.locationName = locationName
        self.eventName = eventName
        self.notes = notes
        self.contact = contact
    }
}
