import Foundation
import SwiftData

@Model
final class Encounter {
    @Attribute(.unique) var id: UUID
    var occurredAt: Date?
    var locationName: String
    var eventName: String
    var notes: String
    var syncMetadataData: Data = Data()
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
        syncMetadata: SyncRecordMetadata? = nil,
        interestTags: [String] = []
    ) {
        self.id = id
        self.occurredAt = occurredAt
        self.locationName = locationName
        self.eventName = eventName
        self.notes = notes
        self.contact = contact
        self.eventRecord = eventRecord
        self.syncMetadataData = Self.encodeSyncMetadata(syncMetadata)
        self.interestTagsData = Self.encodeStrings(interestTags)
    }

    var syncMetadata: SyncRecordMetadata? {
        get { Self.decodeSyncMetadata(from: syncMetadataData) }
        set { syncMetadataData = Self.encodeSyncMetadata(newValue) }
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

    private static func encodeSyncMetadata(_ value: SyncRecordMetadata?) -> Data {
        guard let value else { return Data() }
        return (try? JSONEncoder().encode(value)) ?? Data()
    }

    private static func decodeSyncMetadata(from data: Data) -> SyncRecordMetadata? {
        guard data.isEmpty == false else { return nil }
        return try? JSONDecoder().decode(SyncRecordMetadata.self, from: data)
    }
}
