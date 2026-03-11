import SwiftUI

@main
struct AllMyCirclesApp: App {
    @State private var launchConfiguration = AppLaunchConfiguration.current
    @State private var viewModel: CaptureFlowViewModel
    @State private var sessionClient: AuthSessionClient
    @State private var syncCoordinator: SyncCoordinator
    @State private var syncStatusViewModel: SyncStatusViewModel

    init() {
        let launchConfiguration = AppLaunchConfiguration.current
        let store = try! RelationshipMemoryStore(
            inMemory: launchConfiguration.uiTestMode,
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
        _sessionClient = State(initialValue: sessionClient)
        _syncCoordinator = State(initialValue: syncCoordinator)
        _syncStatusViewModel = State(initialValue: syncStatusViewModel)

        try? viewModel.refreshState()
        Self.applySeededSyncRuntimeState(for: launchConfiguration.uiTestSeedScenario, store: store, sessionClient: sessionClient, syncCoordinator: syncCoordinator)
        Task { @MainActor in
            await syncStatusViewModel.refresh()
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView(
                launchConfiguration: launchConfiguration,
                viewModel: viewModel,
                sessionClient: sessionClient,
                syncCoordinator: syncCoordinator,
                syncStatusViewModel: syncStatusViewModel
            )
        }
    }

    @MainActor
    private static func makeSession(for launchConfiguration: AppLaunchConfiguration) -> AccountSession {
        if launchConfiguration.syncRuntimeMode == .live {
            let email = launchConfiguration.hostedSyncUserID.map { "\($0)@live-sync.local" } ?? "live@example.com"
            return AccountSession(
                status: .signedIn(email: email),
                userID: launchConfiguration.hostedSyncUserID,
                bearerToken: launchConfiguration.hostedSyncBearerToken
            )
        }

        switch launchConfiguration.uiTestSeedScenario {
        case .syncHealthy, .syncNeedsAttention:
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
        case .syncLocalOnly:
            syncCoordinator.simulatePhase(.idle)
        case .circlesAndHistory, .contextualRecall, .ambiguousMatchReview:
            sessionClient.session.status = .signedOut
        }
    }
}
