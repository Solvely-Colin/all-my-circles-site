import Foundation
import Observation

struct RecentPersonSummary: Equatable, Identifiable {
    let id: UUID
    let fullName: String
    let organizationName: String
    let lastEncounterSummary: String
}

struct CircleSummary: Equatable, Identifiable {
    let id: UUID
    let name: String
    let emoji: String
    let notes: String
    let memberCount: Int
    let smartRuleSeedSummary: String
}

struct EncounterTimelineEntry: Equatable, Identifiable {
    let id: UUID
    let occurredAt: Date?
    let locationName: String
    let eventName: String
    let linkedEventName: String?
    let notes: String
    let sourceLabel: String?
}

struct CircleMembershipOption: Equatable, Identifiable {
    let id: UUID
    let name: String
    let emoji: String
    let isMember: Bool
}

struct PersonDetailSnapshot: Equatable {
    let contact: Contact
    let circleNames: [String]
    let encounterTimeline: [EncounterTimelineEntry]
    let sourceCaptures: [SourceCapture]
    let membershipOptions: [CircleMembershipOption]
}

@Observable
@MainActor
final class PeopleOrganizationViewModel {
    private let store: RelationshipMemoryStore

    private(set) var recentPeople: [RecentPersonSummary] = []
    private(set) var circleSummaries: [CircleSummary] = []
    private(set) var availableCircles: [Circle] = []
    private(set) var personDetails: [UUID: PersonDetailSnapshot] = [:]

    init(store: RelationshipMemoryStore) {
        self.store = store
    }

    func refresh() throws {
        let contacts = try store.fetchRecentContacts(limit: 20)
        let circles = try store.fetchCircles()

        availableCircles = circles
        recentPeople = contacts.map(makeRecentSummary)
        circleSummaries = try store.fetchCircleSummaries()
        personDetails = Dictionary(uniqueKeysWithValues: contacts.map { contact in
            (contact.id, makeDetail(for: contact, circles: circles))
        })
    }

    func toggleMembership(contactID: UUID, circleID: UUID) throws {
        try store.setMembership(contactID: contactID, circleID: circleID, isMember: !(personDetails[contactID]?.membershipOptions.first(where: { $0.id == circleID })?.isMember ?? false))
        try refresh()
    }

    func members(forCircleID circleID: UUID) throws -> [RecentPersonSummary] {
        try store.fetchMembers(in: circleID).map(makeRecentSummary)
    }

    func personDetail(for contactID: UUID) -> PersonDetailSnapshot? {
        personDetails[contactID]
    }

    func contact(for contactID: UUID) -> Contact? {
        personDetails[contactID]?.contact
    }

    private func makeRecentSummary(for contact: Contact) -> RecentPersonSummary {
        let latestEncounter = contact.encounters.sorted(by: encounterSort).first
        let encounterParts = [latestEncounter?.eventName, latestEncounter?.locationName]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        return RecentPersonSummary(
            id: contact.id,
            fullName: contact.fullName,
            organizationName: contact.organizationName,
            lastEncounterSummary: encounterParts.joined(separator: " • ")
        )
    }

    private func makeDetail(for contact: Contact, circles: [Circle]) -> PersonDetailSnapshot {
        let membershipOptions = circles
            .map {
                CircleMembershipOption(
                    id: $0.id,
                    name: $0.name,
                    emoji: $0.emoji,
                    isMember: contact.circleIDs.contains($0.id)
                )
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        let circleNames = membershipOptions
            .filter(\.isMember)
            .map(\.name)

        let sourceLabel = contact.sourceCaptures.first.map(sourceLabel(for:))
        let encounterTimeline = contact.encounters
            .sorted(by: encounterSort)
            .map {
                EncounterTimelineEntry(
                    id: $0.id,
                    occurredAt: $0.occurredAt,
                    locationName: $0.locationName,
                    eventName: $0.eventName,
                    linkedEventName: $0.eventRecord?.name,
                    notes: $0.notes,
                    sourceLabel: sourceLabel
                )
            }

        return PersonDetailSnapshot(
            contact: contact,
            circleNames: circleNames,
            encounterTimeline: encounterTimeline,
            sourceCaptures: contact.sourceCaptures.sorted { $0.createdAt > $1.createdAt },
            membershipOptions: membershipOptions
        )
    }

    private func sourceLabel(for capture: SourceCapture) -> String {
        if !capture.originalFilename.isEmpty {
            return capture.originalFilename
        }
        return capture.captureKind.rawValue
    }

    private func encounterSort(lhs: Encounter, rhs: Encounter) -> Bool {
        switch (lhs.occurredAt, rhs.occurredAt) {
        case let (left?, right?):
            if left != right { return left > right }
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        case (nil, nil):
            break
        }

        return lhs.id.uuidString > rhs.id.uuidString
    }
}
