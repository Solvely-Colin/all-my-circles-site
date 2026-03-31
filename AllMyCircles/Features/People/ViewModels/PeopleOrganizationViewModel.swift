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
    let sourceLabels: [String]
}

struct SourceCaptureSummary: Equatable, Identifiable {
    let id: UUID
    let createdAt: Date
    let label: String
    let originalFilename: String
    let confidenceSummary: String?
    let diagnosticsSummary: String?
}

struct MergeOutcomeSummary: Equatable {
    let title: String
    let message: String
    let outcomeLabel: String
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
    let sourceCaptureSummaries: [SourceCaptureSummary]
    let mergeOutcomeSummary: MergeOutcomeSummary?
    let membershipOptions: [CircleMembershipOption]
}

enum VisiblePeopleSection: Equatable {
    case recent
    case results
    case empty
}

struct RecallResultSummary: Equatable, Identifiable {
    let id: UUID
    let fullName: String
    let organizationName: String
    let matchReasons: [ContactRecallMatchReason]
    let matchedTerms: [String]
    let personDetailSnapshot: PersonDetailSnapshot
}

struct RecallDimensionGroup: Identifiable {
    let dimension: ContactRecallMatchDimension
    let results: [RecallResultSummary]
    var id: ContactRecallMatchDimension { dimension }
}

struct EmptyRecallState: Equatable {
    let title: String
    let message: String
    let appliedFiltersSummary: String
}

struct RecentEncounterSummary: Equatable, Identifiable {
    let id: UUID
    let contactID: UUID
    let contactName: String
    let locationName: String
    let eventName: String
    let occurredAt: Date?
    let noteSnippet: String
}

@Observable
@MainActor
final class PeopleOrganizationViewModel {
    private let store: RelationshipMemoryStore
    private static let recentSearchesKey = "recentRecallSearches"
    private static let maxRecentSearches = 8

    private(set) var recentPeople: [RecentPersonSummary] = []
    private(set) var recentEncounterTimeline: [RecentEncounterSummary] = []
    private(set) var circleSummaries: [CircleSummary] = []
    private(set) var availableCircles: [Circle] = []
    private(set) var personDetails: [UUID: PersonDetailSnapshot] = [:]
    private(set) var recallQuery: String = ""
    private(set) var recallFilters: [ContactRecallFilter] = []
    private(set) var recallResults: [RecallResultSummary] = []
    private(set) var visiblePeopleSection: VisiblePeopleSection = .recent
    private(set) var emptyRecallState: EmptyRecallState?
    private(set) var entitlementSummary: EntitlementProjectionSummary?
    private(set) var recentSearches: [String] = []

    var recallResultsByDimension: [RecallDimensionGroup] {
        let orderedDimensions = ContactRecallMatchDimension.allCases.sorted { $0.priority < $1.priority }
        return orderedDimensions.compactMap { dimension in
            let matching = recallResults.filter { $0.matchReasons.first?.dimension == dimension }
            guard !matching.isEmpty else { return nil }
            return RecallDimensionGroup(dimension: dimension, results: matching)
        }
    }

    var contactUsageSummary: ContactUsageSummary? {
        entitlementSummary?.contactUsageSummary
    }

    var blockedCreateReasonCode: String? {
        entitlementSummary?.blockedCreateReasonCode
    }

    var isRecallActive: Bool {
        recallQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    init(store: RelationshipMemoryStore) {
        self.store = store
        self.recentSearches = UserDefaults.standard.stringArray(forKey: Self.recentSearchesKey) ?? []
    }

    func refresh() throws {
        let allContacts = try store.fetchContacts()
        let recentContacts = allContacts
            .sorted(by: Self.recencySort)
            .prefix(20)
            .map { $0 }
        let circles = try store.fetchCircles()
        entitlementSummary = try store.fetchEntitlementSnapshot().projectionSummary

        availableCircles = circles
        recentPeople = recentContacts.map(makeRecentSummary)
        circleSummaries = try store.fetchCircleSummaries()
        personDetails = Dictionary(uniqueKeysWithValues: allContacts.map { contact in
            (contact.id, makeDetail(for: contact, circles: circles))
        })
        recentEncounterTimeline = buildEncounterTimeline(from: allContacts, limit: 100)
        try refreshRecallState()
    }

    private static func recencySort(_ lhs: Contact, _ rhs: Contact) -> Bool {
        let lDate = lhs.encounters.compactMap(\.occurredAt).max() ?? lhs.updatedAt
        let rDate = rhs.encounters.compactMap(\.occurredAt).max() ?? rhs.updatedAt
        return lDate > rDate
    }

    private func buildEncounterTimeline(from contacts: [Contact], limit: Int) -> [RecentEncounterSummary] {
        contacts
            .flatMap { contact in
                contact.encounters.map { (contact, $0) }
            }
            .sorted { lhs, rhs in encounterSort(lhs: lhs.1, rhs: rhs.1) }
            .prefix(limit)
            .map { contact, encounter in
                RecentEncounterSummary(
                    id: encounter.id,
                    contactID: contact.id,
                    contactName: contact.fullName,
                    locationName: encounter.locationName,
                    eventName: encounter.eventName,
                    occurredAt: encounter.occurredAt,
                    noteSnippet: encounter.notes
                )
            }
    }

    func updateRecallQuery(_ query: String) throws {
        recallQuery = query
        try refreshRecallState()
    }

    func saveRecentSearch(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var searches = recentSearches.filter { $0.lowercased() != trimmed.lowercased() }
        searches.insert(trimmed, at: 0)
        recentSearches = Array(searches.prefix(Self.maxRecentSearches))
        UserDefaults.standard.set(recentSearches, forKey: Self.recentSearchesKey)
    }

    func removeRecentSearch(_ query: String) {
        recentSearches = recentSearches.filter { $0 != query }
        UserDefaults.standard.set(recentSearches, forKey: Self.recentSearchesKey)
    }

    func setRecallFilters(_ filters: [ContactRecallFilter]) throws {
        recallFilters = filters
        try refreshRecallState()
    }

    func createCircle(name: String, emoji: String, notes: String) throws {
        let circle = Circle(name: name, emoji: emoji, notes: notes)
        try store.save(circle: circle)
        try refresh()
    }

    func updateCircle(id: UUID, name: String, emoji: String, notes: String) throws {
        try store.updateCircle(id: id, name: name, emoji: emoji, notes: notes)
        try refresh()
    }

    func deleteCircle(id: UUID) throws {
        try store.deleteCircle(id: id)
        try refresh()
    }

    func toggleMembership(contactID: UUID, circleID: UUID) throws {
        try store.setMembership(contactID: contactID, circleID: circleID, isMember: !(personDetails[contactID]?.membershipOptions.first(where: { $0.id == circleID })?.isMember ?? false))
        try refresh()
    }

    func members(forCircleID circleID: UUID) throws -> [RecentPersonSummary] {
        try store.fetchMembers(in: circleID).map(makeRecentSummary)
    }

    func logEncounter(
        contactID: UUID,
        occurredAt: Date?,
        locationName: String,
        eventName: String,
        notes: String
    ) throws {
        try store.recordEncounter(
            for: contactID,
            occurredAt: occurredAt,
            locationName: locationName,
            eventName: eventName,
            notes: notes
        )
        try refresh()
    }

    func personDetail(for contactID: UUID) -> PersonDetailSnapshot? {
        personDetails[contactID]
    }

    func contact(for contactID: UUID) -> Contact? {
        personDetails[contactID]?.contact
    }

    private func refreshRecallState() throws {
        guard isRecallActive else {
            recallResults = []
            emptyRecallState = nil
            visiblePeopleSection = .recent
            return
        }

        let results = try store.fetchContacts(matching: .text(recallQuery), filters: recallFilters)
        let circles = availableCircles.isEmpty ? try store.fetchCircles() : availableCircles

        recallResults = results.compactMap { result in
            guard let detail = personDetails[result.contact.id] ?? makeOptionalDetail(for: result.contact, circles: circles) else {
                return nil
            }
            return RecallResultSummary(
                id: result.id,
                fullName: result.contact.fullName,
                organizationName: result.contact.organizationName,
                matchReasons: result.matchReasons,
                matchedTerms: result.matchedTerms,
                personDetailSnapshot: detail
            )
        }

        if recallResults.isEmpty {
            let diagnostics = try store.recallDiagnostics(for: .text(recallQuery), filters: recallFilters)
            emptyRecallState = EmptyRecallState(
                title: "No recall matches",
                message: diagnostics?.emptyStateReason == .noMatches
                    ? "Try a different name, company, event, location, note, or interest."
                    : "",
                appliedFiltersSummary: describe(filters: recallFilters, circles: circles)
            )
            visiblePeopleSection = .empty
        } else {
            emptyRecallState = nil
            visiblePeopleSection = .results
        }
    }

    private func describe(filters: [ContactRecallFilter], circles: [Circle]) -> String {
        let circleNames = filters.flatMap { filter -> [String] in
            switch filter {
            case .circleIDs(let ids):
                return ids.compactMap { id in circles.first(where: { $0.id == id })?.name }
            case .eventIDs:
                return []
            }
        }
        return circleNames.joined(separator: ", ")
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

    private func makeOptionalDetail(for contact: Contact, circles: [Circle]) -> PersonDetailSnapshot? {
        makeDetail(for: contact, circles: circles)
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

        let sortedSourceCaptures = contact.sourceCaptures.sorted { $0.createdAt > $1.createdAt }
        let allSourceLabels = Array(NSOrderedSet(array: sortedSourceCaptures.map(sourceLabel(for:)))) as? [String] ?? []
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
                    sourceLabel: allSourceLabels.first,
                    sourceLabels: allSourceLabels
                )
            }

        return PersonDetailSnapshot(
            contact: contact,
            circleNames: circleNames,
            encounterTimeline: encounterTimeline,
            sourceCaptures: sortedSourceCaptures,
            sourceCaptureSummaries: sortedSourceCaptures.map(makeSourceCaptureSummary(for:)),
            mergeOutcomeSummary: makeMergeOutcomeSummary(for: contact),
            membershipOptions: membershipOptions
        )
    }

    private func sourceLabel(for capture: SourceCapture) -> String {
        switch capture.captureKind {
        case .businessCardImage:
            return "Business Card"
        case .eventBadgeImage:
            return "Event Badge"
        case .manualQuickAdd:
            return "Quick Add"
        case .emailSignatureText:
            return "Email Signature"
        case .linkedInProfileURL:
            return "LinkedIn URL"
        case .phoneContactCard:
            return "Phone Contact"
        }
    }

    private func makeSourceCaptureSummary(for capture: SourceCapture) -> SourceCaptureSummary {
        SourceCaptureSummary(
            id: capture.id,
            createdAt: capture.createdAt,
            label: sourceLabel(for: capture),
            originalFilename: capture.originalFilename,
            confidenceSummary: confidenceSummary(for: capture),
            diagnosticsSummary: diagnosticsSummary(for: capture)
        )
    }

    private func makeMergeOutcomeSummary(for contact: Contact) -> MergeOutcomeSummary? {
        guard let diagnostics = contact.mergeDiagnostics else { return nil }

        switch diagnostics.outcome {
        case .mergedIntoExisting:
            return MergeOutcomeSummary(
                title: "Merge outcome",
                message: "This saved memory merged a new draft into an existing person, preserving prior encounters and source captures.",
                outcomeLabel: "Merged into existing person"
            )
        case .keptSeparate:
            return MergeOutcomeSummary(
                title: "Save outcome",
                message: "This saved memory stayed separate even though a candidate match was considered during review.",
                outcomeLabel: "Kept as separate person"
            )
        case .none:
            return nil
        }
    }

    private func confidenceSummary(for capture: SourceCapture) -> String? {
        guard let confidenceScore = capture.confidenceScore else { return nil }
        let percent = Int((confidenceScore * 100).rounded())
        return "Confidence \(percent)%"
    }

    private func diagnosticsSummary(for capture: SourceCapture) -> String? {
        if let importErrorCode = capture.importErrorCode,
           importErrorCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
            return "Import issue: \(importErrorCode)"
        }

        let diagnostics = capture.importDiagnostics.map { $0.rawValue.replacingOccurrences(of: "_", with: " ") }
        guard diagnostics.isEmpty == false else { return nil }
        return diagnostics.joined(separator: ", ")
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
