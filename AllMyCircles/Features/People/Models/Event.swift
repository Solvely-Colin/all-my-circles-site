import Foundation
import SwiftData

@Model
final class Event {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var updatedAt: Date
    var name: String
    var venueName: String
    var notes: String

    @Relationship(deleteRule: .nullify, inverse: \Encounter.eventRecord)
    var encounters: [Encounter]

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        updatedAt: Date = .now,
        name: String,
        venueName: String = "",
        notes: String = "",
        encounters: [Encounter] = []
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.name = name
        self.venueName = venueName
        self.notes = notes
        self.encounters = encounters
    }

    func markUpdated() {
        updatedAt = .now
    }
}
