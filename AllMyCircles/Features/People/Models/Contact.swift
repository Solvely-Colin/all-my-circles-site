import Foundation
import SwiftData

@Model
final class Contact {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var updatedAt: Date
    var fullName: String
    var givenName: String
    var familyName: String
    var organizationName: String
    var roleTitle: String
    var emailAddress: String
    var phoneNumber: String
    var linkedInURL: String
    var notes: String
    var interestTagsData: Data = Data("[]".utf8)

    @Relationship(deleteRule: .cascade, inverse: \Encounter.contact)
    var encounters: [Encounter]

    @Relationship(deleteRule: .cascade, inverse: \SourceCapture.contact)
    var sourceCaptures: [SourceCapture]

    var circleIDsData: Data = Data("[]".utf8)

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        updatedAt: Date = .now,
        fullName: String,
        givenName: String = "",
        familyName: String = "",
        organizationName: String = "",
        roleTitle: String = "",
        emailAddress: String = "",
        phoneNumber: String = "",
        linkedInURL: String = "",
        notes: String = "",
        interestTags: [String] = [],
        encounters: [Encounter] = [],
        sourceCaptures: [SourceCapture] = [],
        circleIDs: [UUID] = []
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.fullName = fullName
        self.givenName = givenName
        self.familyName = familyName
        self.organizationName = organizationName
        self.roleTitle = roleTitle
        self.emailAddress = emailAddress
        self.phoneNumber = phoneNumber
        self.linkedInURL = linkedInURL
        self.notes = notes
        self.interestTagsData = Self.encodeStrings(interestTags)
        self.encounters = encounters
        self.sourceCaptures = sourceCaptures
        self.circleIDsData = Self.encodeUUIDs(circleIDs)
    }

    var mostRecentEncounterAt: Date? {
        encounters.compactMap(\.occurredAt).max()
    }

    var circleIDs: [UUID] {
        get { Self.decodeUUIDs(from: circleIDsData) }
        set { circleIDsData = Self.encodeUUIDs(newValue) }
    }

    var interestTags: [String] {
        get { Self.decodeStrings(from: interestTagsData) }
        set { interestTagsData = Self.encodeStrings(newValue) }
    }

    var circles: [Circle] {
        circleIDs.map { Circle(id: $0, name: "") }
    }

    private static func encodeUUIDs(_ ids: [UUID]) -> Data {
        (try? JSONEncoder().encode(ids)) ?? Data("[]".utf8)
    }

    private static func decodeUUIDs(from data: Data) -> [UUID] {
        (try? JSONDecoder().decode([UUID].self, from: data)) ?? []
    }

    private static func encodeStrings(_ values: [String]) -> Data {
        (try? JSONEncoder().encode(values)) ?? Data("[]".utf8)
    }

    private static func decodeStrings(from data: Data) -> [String] {
        (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }
}
