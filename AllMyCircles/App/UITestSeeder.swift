import Foundation

@MainActor
enum UITestSeeder {
    static func seedIfNeeded(into store: RelationshipMemoryStore, scenario: AppLaunchConfiguration.UITestSeedScenario?) throws {
        guard let scenario else { return }
        let existingContacts = try store.fetchContacts()
        if existingContacts.isEmpty == false {
            switch scenario {
            case .entitlementFreeAtLimit, .entitlementPaid, .entitlementStale:
                try seedEntitlementPeople(into: store, existingContacts: existingContacts)
            case .circlesAndHistory, .contextualRecall, .ambiguousMatchReview, .syncLocalOnly, .syncHealthy, .syncNeedsAttention:
                return
            }
            return
        }

        switch scenario {
        case .circlesAndHistory:
            try seedCirclesAndHistory(into: store)
        case .contextualRecall:
            try seedContextualRecall(into: store)
        case .ambiguousMatchReview:
            try seedAmbiguousMatchReview(into: store)
        case .syncLocalOnly:
            try seedSyncLocalOnly(into: store)
        case .syncHealthy:
            try seedSyncHealthy(into: store)
        case .syncNeedsAttention:
            try seedSyncNeedsAttention(into: store)
        case .entitlementFreeAtLimit, .entitlementPaid, .entitlementStale:
            try seedEntitlementPeople(into: store)
        }
    }

    private static func seedCirclesAndHistory(into store: RelationshipMemoryStore) throws {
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

    private static func seedContextualRecall(into store: RelationshipMemoryStore) throws {
        let jordanDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            organizationName: "Studio North",
            notes: "Climate and community operator",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_500_000),
                    locationName: "Pier 48",
                    eventName: "Founder Dinner",
                    notes: "Climate salon follow-up"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "recall-jordan")]
        )
        let morganDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Morgan Diaz",
            organizationName: "River Labs",
            notes: "Community systems builder",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_300_000),
                    locationName: "Mission Cafe",
                    eventName: "Coffee Follow-up",
                    notes: "Partnership conversation"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "recall-morgan")]
        )
        let priyaDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Priya Shah",
            organizationName: "Atlas Bio",
            notes: "Healthtech tooling",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_699_900_000),
                    locationName: "Design Hall",
                    eventName: "Health Jam",
                    notes: "Bio tooling intro"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "recall-priya")]
        )

        let jordan = try store.finalizeDraft(id: jordanDraft.id)
        let morgan = try store.finalizeDraft(id: morganDraft.id)
        _ = try store.finalizeDraft(id: priyaDraft.id)

        let builders = Circle(
            name: "Builders",
            emoji: "⚒️",
            notes: "People building founder communities",
            smartRuleSeedMetadata: ["interests": ["community", "founders"], "event": "Founder Dinner"]
        )
        let climateCircle = Circle(
            name: "Climate",
            emoji: "🌱",
            notes: "Climate operators and investors",
            smartRuleSeedMetadata: ["interest": "climate"]
        )
        let founderDinner = Event(name: "Founder Dinner", venueName: "Pier 48", notes: "Quarterly founder salon")

        try store.save(circle: builders)
        try store.save(circle: climateCircle)
        try store.save(event: founderDinner)
        try store.addContact(jordan, to: builders)
        try store.addContact(jordan, to: climateCircle)
        try store.addContact(morgan, to: builders)
        try store.linkMostRecentEncounter(for: jordan, to: founderDinner)
        try store.recordEncounter(
            for: morgan.id,
            occurredAt: Date(timeIntervalSince1970: 1_700_100_000),
            locationName: "Pier 48",
            eventName: "Founder Dinner",
            notes: "Founder dinner introduction",
            eventID: founderDinner.id
        )
        try store.recordEncounter(
            for: jordan.id,
            occurredAt: Date(timeIntervalSince1970: 1_700_600_000),
            locationName: "Mission Cafe",
            eventName: "Climate Breakfast",
            notes: "Community climate planning"
        )
    }

    private static func seedAmbiguousMatchReview(into store: RelationshipMemoryStore) throws {
        for (index, location) in ["Pier 48", "Mission Cafe"].enumerated() {
            let draft = try store.createDraft(
                captureEntryPoint: .quickAdd,
                processingState: .readyForReview,
                fullName: "Alex Rivera",
                organizationName: "Northstar Labs",
                encounterDrafts: [
                    EncounterDraft(
                        occurredAt: Date(timeIntervalSince1970: 1_701_600_000 + Double(index * 1000)),
                        locationName: location,
                        eventName: "Founder Dinner",
                        notes: "Seeded ambiguous match \(index)"
                    )
                ],
                sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "ambiguous-\(index)")]
            )
            _ = try store.finalizeDraft(id: draft.id)
        }

        let importedDraft = try store.createDraft(
            captureEntryPoint: .linkedInURL,
            processingState: .readyForReview,
            fullName: "Alex Rivera",
            organizationName: "Northstar Labs",
            linkedInURL: "https://www.linkedin.com/in/alexrivera",
            importProvenance: .linkedInURL,
            importRawSourceText: "https://www.linkedin.com/in/alexrivera",
            importRawSourceReference: "linkedin.com/in/alexrivera",
            importConfidenceScore: 0.91,
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_610_000),
                    locationName: "Downtown Hotel",
                    eventName: "Founder Dinner",
                    notes: "Met through Morgan"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .linkedInProfileURL, originalFilename: "linkedin-url")]
        )
        _ = try store.matchCandidates(forDraftID: importedDraft.id)
    }

    private static func seedSyncLocalOnly(into store: RelationshipMemoryStore) throws {
        _ = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Offline Draft",
            organizationName: "Local Only Co",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_700_000),
                    locationName: "Neighborhood Cafe",
                    eventName: "Quick Intro",
                    notes: "Seeded local-only draft"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "offline-draft")]
        )
    }

    private static func seedSyncHealthy(into store: RelationshipMemoryStore) throws {
        let draft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Healthy Sync",
            organizationName: "Synced Labs",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_710_000),
                    locationName: "Pier 48",
                    eventName: "Founder Dinner",
                    notes: "Seeded healthy sync state"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "healthy-sync")]
        )
        _ = try store.finalizeDraft(id: draft.id)
    }

    private static func seedSyncNeedsAttention(into store: RelationshipMemoryStore) throws {
        let draft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Failed Sync",
            organizationName: "Attention Labs",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_720_000),
                    locationName: "Mission Cafe",
                    eventName: "Retry Needed",
                    notes: "Seeded failure state"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "failed-sync")]
        )
        _ = try store.finalizeDraft(id: draft.id)
    }

    private static func seedEntitlementPeople(
        into store: RelationshipMemoryStore,
        existingContacts: [Contact]? = nil
    ) throws {
        let persistedContacts: [Contact]
        if let existingContacts {
            persistedContacts = existingContacts
        } else {
            persistedContacts = try store.fetchContacts()
        }
        var jordan = persistedContacts.first(where: { $0.fullName == "Jordan Builder" })
        let startingIndex = persistedContacts.count + 1

        if startingIndex <= 20 {
            for index in startingIndex...20 {
                let fullName = index == 20 ? "Jordan Builder" : "Seed Person \(index)"
                let organizationName = index == 20 ? "Northstar Studio" : "Org \(index)"
                let notes = index == 20 ? "Climate community builder" : "Seed note \(index)"
                let draft = try store.createDraft(
                    captureEntryPoint: .quickAdd,
                    processingState: .readyForReview,
                    fullName: fullName,
                    organizationName: organizationName,
                    emailAddress: "person\(index)@example.com",
                    notes: notes,
                    encounterDrafts: [
                        EncounterDraft(
                            occurredAt: Date(timeIntervalSince1970: 1_701_900_000 + Double(index)),
                            locationName: "Atlas Hall \(index)",
                            eventName: "Founder Session \(index)",
                            notes: notes
                        )
                    ],
                    sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "seed-\(index)")]
                )
                let contact = try store.finalizeDraft(id: draft.id)
                if index == 20 {
                    jordan = contact
                }
            }
        }

        if let jordan,
           try store.fetchCircles().contains(where: { $0.name == "Builders" }) == false {
            let builders = Circle(
                name: "Builders",
                emoji: "⚒️",
                notes: "Existing memberships should stay visible while create is blocked.",
                smartRuleSeedMetadata: ["interest": "climate"]
            )
            try store.save(circle: builders)
            try store.addContact(jordan, to: builders)
        }
    }
}
