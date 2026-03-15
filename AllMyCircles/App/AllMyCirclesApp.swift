import SwiftUI

@main
struct AllMyCirclesApp: App {
    @State private var launchConfiguration = AppLaunchConfiguration.current
    @State private var viewModel: CaptureFlowViewModel
    @State private var sessionClient: AuthSessionClient
    @State private var syncCoordinator: SyncCoordinator
    @State private var syncStatusViewModel: SyncStatusViewModel
    @State private var entitlementStatusViewModel: EntitlementStatusViewModel

    init() {
        let launchConfiguration = AppLaunchConfiguration.current
        let store = try! RelationshipMemoryStore(
<<<<<<< HEAD
<<<<<<< HEAD
            inMemory: launchConfiguration.prefersInMemoryStoreForUITests,
=======
            inMemory: false,
>>>>>>> gsd/M002/S04
=======
            inMemory: launchConfiguration.prefersInMemoryStoreForUITests,
>>>>>>> gsd/M003/S01
            resetOnLaunch: launchConfiguration.resetPersistentStores
        )
        let extractionService: TextExtractionServicing = launchConfiguration.useFixtureCaptureData
            ? FixtureTextExtractionService()
            : FixtureTextExtractionService()
        _launchConfiguration = State(initialValue: launchConfiguration)

        if launchConfiguration.uiTestMode {
            try? UITestSeeder.seedIfNeeded(into: store, scenario: launchConfiguration.uiTestSeedScenario)
        }

        let viewModel = CaptureFlowViewModel(
            store: store,
            sourceAssetStore: SourceAssetStore(),
            textExtractionService: extractionService
        )
        _viewModel = State(initialValue: viewModel)

        let sessionClient = AuthSessionClient(session: Self.makeSession(for: launchConfiguration))
        let syncBackend = Self.makeSyncBackend(for: launchConfiguration, sessionClient: sessionClient)
        let syncCoordinator = SyncCoordinator(store: store, backend: syncBackend)
        let syncStatusViewModel = SyncStatusViewModel(session: sessionClient, store: store, coordinator: syncCoordinator)
        let entitlementStatusViewModel = EntitlementStatusViewModel(
            session: sessionClient,
            store: store,
            client: Self.makeEntitlementSnapshotClient(for: launchConfiguration)
        )
        _sessionClient = State(initialValue: sessionClient)
        _syncCoordinator = State(initialValue: syncCoordinator)
        _syncStatusViewModel = State(initialValue: syncStatusViewModel)
        _entitlementStatusViewModel = State(initialValue: entitlementStatusViewModel)

        try? viewModel.refreshState()
        Self.applySeededSyncRuntimeState(
            for: launchConfiguration.uiTestSeedScenario,
            store: store,
            sessionClient: sessionClient,
            syncCoordinator: syncCoordinator
        )
        Self.applySeededEntitlementRuntimeState(for: launchConfiguration.uiTestSeedScenario, store: store)
        try? viewModel.refreshState()

        Task { @MainActor in
            await syncStatusViewModel.refresh()
            await entitlementStatusViewModel.refresh()
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView(
                launchConfiguration: launchConfiguration,
                viewModel: viewModel,
                sessionClient: sessionClient,
                syncCoordinator: syncCoordinator,
                syncStatusViewModel: syncStatusViewModel,
                entitlementStatusViewModel: entitlementStatusViewModel
            )
        }
    }

    @MainActor
    private static func makeSession(for launchConfiguration: AppLaunchConfiguration) -> AccountSession {
        if launchConfiguration.syncRuntimeMode == .live || launchConfiguration.entitlementRuntimeMode == .live {
            let email = launchConfiguration.hostedSyncUserID.map { "\($0)@live-sync.local" } ?? "live@example.com"
            return AccountSession(
                status: .signedIn(email: email),
                userID: launchConfiguration.hostedSyncUserID,
                bearerToken: launchConfiguration.hostedSyncBearerToken
            )
        }

        switch launchConfiguration.uiTestSeedScenario {
        case .syncHealthy, .syncNeedsAttention, .entitlementFreeAtLimit, .entitlementPaid, .entitlementStale:
            return AccountSession(status: .signedIn(email: "morgan@example.com"), userID: "seed-user")
        case .circlesAndHistory, .contextualRecall, .ambiguousMatchReview, .syncLocalOnly, nil:
            return AccountSession(status: .signedOut)
        }
    }

    static func makeSyncBackend(for launchConfiguration: AppLaunchConfiguration, sessionClient: AuthSessionClient) -> SyncBackendClient {
        guard launchConfiguration.syncRuntimeMode == .live,
              let baseURLString = launchConfiguration.hostedSyncBaseURL,
              let baseURL = URL(string: baseURLString.trimmingCharacters(in: .whitespacesAndNewlines)),
              let userID = sessionClient.session.userID else {
            return SyncBackendClientFake()
        }

        return LiveSyncBackendClient(
            configuration: HostedSyncRuntimeConfiguration(
                baseURL: baseURL,
                userID: userID,
                bearerToken: sessionClient.session.bearerToken
            )
        )
    }

    static func makeEntitlementSnapshotClient(for launchConfiguration: AppLaunchConfiguration) -> EntitlementSnapshotClient? {
        guard let configuration = launchConfiguration.hostedEntitlementRuntimeConfiguration else {
            return nil
        }

        return LiveEntitlementSnapshotClient(configuration: configuration)
    }

    @MainActor
    private static func applySeededSyncRuntimeState(
        for scenario: AppLaunchConfiguration.UITestSeedScenario?,
        store: RelationshipMemoryStore,
        sessionClient: AuthSessionClient,
        syncCoordinator: SyncCoordinator
    ) {
        guard let scenario else { return }

        switch scenario {
        case .syncHealthy:
            if let contact = try? store.fetchContacts().first {
                try? store.markSyncSuccess(
                    for: contact.id,
                    entityType: .contact,
                    remoteRecordID: "contact-healthy",
                    syncedAt: Date(timeIntervalSince1970: 1_701_730_000)
                )
            }
            syncCoordinator.simulatePhase(.idle)
        case .syncNeedsAttention:
            if let contact = try? store.fetchContacts().first {
                try? store.recordSyncFailure(
                    for: contact.id,
                    entityType: .contact,
                    phase: .assetUpload,
                    code: "sync.asset.timeout",
                    message: "Upload timed out",
                    at: Date(timeIntervalSince1970: 1_701_740_000)
                )
            }
            syncCoordinator.simulatePhase(.needsAttention)
        case .syncLocalOnly, .entitlementFreeAtLimit, .entitlementPaid, .entitlementStale:
            syncCoordinator.simulatePhase(.idle)
        case .circlesAndHistory, .contextualRecall, .ambiguousMatchReview:
            sessionClient.session.status = .signedOut
        }
    }

    @MainActor
    private static func applySeededEntitlementRuntimeState(
        for scenario: AppLaunchConfiguration.UITestSeedScenario?,
        store: RelationshipMemoryStore
    ) {
        guard let scenario else { return }
        guard [.entitlementFreeAtLimit, .entitlementPaid, .entitlementStale].contains(scenario) else { return }

        let usedContacts = (try? store.fetchContacts().count) ?? 0
        store.setEntitlementSnapshot(seededEntitlementSnapshot(for: scenario, usedContacts: usedContacts))
    }

    private static func seededEntitlementSnapshot(
        for scenario: AppLaunchConfiguration.UITestSeedScenario,
        usedContacts: Int
    ) -> EntitlementSnapshot {
        let normalizedUsed = max(usedContacts, 0)

        switch scenario {
        case .entitlementPaid:
            return EntitlementSnapshot(
                tier: .paid,
                source: .backendAuthenticated,
                contactUsage: ContactUsageSnapshot(used: normalizedUsed, limit: nil, remaining: nil),
                featureGates: EntitlementFeatureGates(
                    followUpReminders: true,
                    workspaceExport: true,
                    bulkOperations: true
                ),
                refresh: EntitlementRefreshMetadata(
                    fetchedAt: Date(timeIntervalSince1970: 1_701_950_000),
                    lastSuccessfulAt: Date(timeIntervalSince1970: 1_701_949_000),
                    staleAfterSeconds: EntitlementSnapshot.defaultRefreshWindowSeconds,
                    isStale: false
                ),
                attention: EntitlementAttentionState(state: .ok, code: nil, summary: nil)
            )
        case .entitlementStale:
            return EntitlementSnapshot(
                tier: .free,
                source: .backendAuthenticated,
                contactUsage: ContactUsageSnapshot(
                    used: normalizedUsed,
                    limit: EntitlementSnapshot.defaultFreeContactLimit,
                    remaining: max(EntitlementSnapshot.defaultFreeContactLimit - normalizedUsed, 0)
                ),
                featureGates: EntitlementFeatureGates(
                    followUpReminders: false,
                    workspaceExport: false,
                    bulkOperations: false
                ),
                refresh: EntitlementRefreshMetadata(
                    fetchedAt: Date(timeIntervalSince1970: 1_701_950_000),
                    lastSuccessfulAt: Date(timeIntervalSince1970: 1_701_949_000),
                    staleAfterSeconds: EntitlementSnapshot.defaultRefreshWindowSeconds,
                    isStale: true
                ),
                attention: EntitlementAttentionState(
                    state: .needsAttention,
                    code: .snapshotStale,
                    summary: "The backend-authenticated entitlement snapshot is stale."
                )
            )
        case .entitlementFreeAtLimit:
            return EntitlementSnapshot(
                tier: .free,
                source: .backendAuthenticated,
                contactUsage: ContactUsageSnapshot(
                    used: normalizedUsed,
                    limit: EntitlementSnapshot.defaultFreeContactLimit,
                    remaining: max(EntitlementSnapshot.defaultFreeContactLimit - normalizedUsed, 0)
                ),
                featureGates: EntitlementFeatureGates(
                    followUpReminders: false,
                    workspaceExport: false,
                    bulkOperations: false
                ),
                refresh: EntitlementRefreshMetadata(
                    fetchedAt: Date(timeIntervalSince1970: 1_701_950_000),
                    lastSuccessfulAt: Date(timeIntervalSince1970: 1_701_949_000),
                    staleAfterSeconds: EntitlementSnapshot.defaultRefreshWindowSeconds,
                    isStale: false
                ),
                attention: EntitlementAttentionState(state: .ok, code: nil, summary: nil)
            )
        case .circlesAndHistory, .contextualRecall, .ambiguousMatchReview, .syncLocalOnly, .syncHealthy, .syncNeedsAttention:
            return EntitlementSnapshot.defaultFreeTier(usedContacts: normalizedUsed)
        }
    }
}
