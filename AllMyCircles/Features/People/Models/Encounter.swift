import Foundation
import SwiftData

@Model
final class Encounter {
    @Attribute(.unique) var id: UUID
    var occurredAt: Date?
    var locationName: String
    var eventName: String
    var notes: String
    var interestTagsData: Data = Data("[]".utf8)
    var contact: Contact?
    var eventRecord: Event?

    init(
        id: UUID = UUID(),
        occurredAt: Date? = nil,
        locationName: String = "",
        eventName: String = "",
        notes: String = "",
        contact: Contact? = nil,
        eventRecord: Event? = nil,
        interestTags: [String] = []
    ) {
        self.id = id
        self.occurredAt = occurredAt
        self.locationName = locationName
        self.eventName = eventName
        self.notes = notes
        self.contact = contact
        self.eventRecord = eventRecord
        self.interestTagsData = Self.encodeStrings(interestTags)
    }

    var interestTags: [String] {
        get { Self.decodeStrings(from: interestTagsData) }
        set { interestTagsData = Self.encodeStrings(newValue) }
    }

    private static func encodeStrings(_ values: [String]) -> Data {
        (try? JSONEncoder().encode(values)) ?? Data("[]".utf8)
    }

    private static func decodeStrings(from data: Data) -> [String] {
        (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }
}
