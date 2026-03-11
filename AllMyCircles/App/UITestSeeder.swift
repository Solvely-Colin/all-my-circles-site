import Foundation

@MainActor
enum UITestSeeder {
    static func seedIfNeeded(into store: RelationshipMemoryStore, scenario: String?) throws {
        guard scenario == "circlesAndHistory" else { return }
        guard try store.fetchContacts().isEmpty else { return }

        let morganDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Morgan Diaz",
            organizationName: "River Labs",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_300_000),
                    locationName: "Mission Cafe",
                    eventName: "Coffee Follow-up",
                    notes: "Talked about partnership"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "quick-add")]
        )
        let taylorDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Taylor Kim",
            organizationName: "Northstar Studio",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_100_000),
                    locationName: "Design Hall",
                    eventName: "Product Jam",
                    notes: "Discussed product design"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "quick-add")]
        )

        let morgan = try store.finalizeDraft(id: morganDraft.id)
        let taylor = try store.finalizeDraft(id: taylorDraft.id)

        let circle = Circle(
            name: "Product Friends",
            emoji: "🧠",
            notes: "People building product together",
            smartRuleSeedMetadata: ["source": "manual"]
        )
        let founderDinner = Event(name: "Founder Dinner", venueName: "Pier 48", notes: "Quarterly dinner")

        try store.save(circle: circle)
        try store.save(event: founderDinner)
        try store.addContact(morgan, to: circle)
        try store.addContact(taylor, to: circle)
        try store.linkMostRecentEncounter(for: morgan, to: founderDinner)
        try store.recordEncounter(
            for: morgan.id,
            occurredAt: Date(timeIntervalSince1970: 1_700_000_000),
            locationName: "Pier 48",
            eventName: "Founder Dinner",
            notes: "First meeting",
            eventID: founderDinner.id
        )
    }
}
