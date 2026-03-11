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

    @Relationship(deleteRule: .cascade, inverse: \Encounter.contact)
    var encounters: [Encounter]

    @Relationship(deleteRule: .cascade, inverse: \SourceCapture.contact)
    var sourceCaptures: [SourceCapture]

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
        encounters: [Encounter] = [],
        sourceCaptures: [SourceCapture] = []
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
        self.encounters = encounters
        self.sourceCaptures = sourceCaptures
    }
}
