import SwiftUI

struct RootView: View {
    let launchConfiguration: AppLaunchConfiguration
    @Bindable var viewModel: CaptureFlowViewModel
    let sessionClient: AuthSessionClient
    let syncCoordinator: SyncCoordinator
    @Bindable var syncStatusViewModel: SyncStatusViewModel
    @Bindable var entitlementStatusViewModel: EntitlementStatusViewModel
    @State private var organizationViewModel: PeopleOrganizationViewModel

    init(
        launchConfiguration: AppLaunchConfiguration,
        viewModel: CaptureFlowViewModel,
        sessionClient: AuthSessionClient,
        syncCoordinator: SyncCoordinator,
        syncStatusViewModel: SyncStatusViewModel,
        entitlementStatusViewModel: EntitlementStatusViewModel
    ) {
        self.launchConfiguration = launchConfiguration
        self.viewModel = viewModel
        self.sessionClient = sessionClient
        self.syncCoordinator = syncCoordinator
        self.syncStatusViewModel = syncStatusViewModel
        self.entitlementStatusViewModel = entitlementStatusViewModel
        _organizationViewModel = State(initialValue: PeopleOrganizationViewModel(store: viewModel.store))
    }

    private var fixtureModeLabel: String {
        launchConfiguration.useFixtureCaptureData ? "Fixture capture mode: enabled" : "Fixture capture mode: disabled"
    }

    private var uiTestModeLabel: String {
        launchConfiguration.uiTestMode ? "UI test mode: enabled" : "UI test mode: disabled"
    }

    private var resetStoresLabel: String {
        launchConfiguration.resetPersistentStores ? "Persistent store reset on launch: enabled" : "Persistent store reset on launch: disabled"
    }

    var body: some View {
        TabView {
            NavigationStack {
                VStack(alignment: .leading, spacing: 16) {
                    Text("AllMyCircles")
                        .font(.largeTitle.bold())
                    Text(fixtureModeLabel)
                        .accessibilityIdentifier("fixtureModeValue")
                    Text(uiTestModeLabel)
                        .accessibilityIdentifier("uiTestModeValue")
                    Text(resetStoresLabel)
                        .accessibilityIdentifier("resetStoresValue")
                    EntitlementStatusView(
                        viewModel: entitlementStatusViewModel,
                        embedded: true,
                        identifierPrefix: "captureEntitlement"
                    )
                    CaptureHomeView(viewModel: viewModel, launchConfiguration: launchConfiguration)
                    Text("Shared draft-first capture pipeline active.")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("bootstrapMessage")
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .navigationTitle("Capture")
            }
            .tabItem {
                Label("Capture", systemImage: "camera.viewfinder")
            }

            NavigationStack {
                PeopleHomeView(
                    viewModel: viewModel,
                    organizationViewModel: organizationViewModel,
                    entitlementStatusViewModel: entitlementStatusViewModel
                )
            }
            .tabItem {
                Label("People", systemImage: "person.2")
            }

            NavigationStack {
                CirclesHomeView(organizationViewModel: organizationViewModel)
            }
            .tabItem {
                Label("Circles", systemImage: "person.3")
            }

            NavigationStack {
                EntitlementStatusView(viewModel: entitlementStatusViewModel, identifierPrefix: "planEntitlement")
            }
            .tabItem {
                Label("Plan", systemImage: "creditcard")
            }

            NavigationStack {
                SyncStatusView(viewModel: syncStatusViewModel)
            }
            .tabItem {
                Label("Sync", systemImage: syncTabIcon)
            }
        }
        .task {
            try? viewModel.refreshState()
            try? organizationViewModel.refresh()
            await entitlementStatusViewModel.refresh()
            await syncStatusViewModel.refresh()
        }
        .task(id: refreshKey) {
            try? viewModel.refreshState()
            try? organizationViewModel.refresh()
            await entitlementStatusViewModel.refresh()
            await syncStatusViewModel.refresh()
        }
    }

    private var refreshKey: Int {
        viewModel.savedContacts.count
            + (viewModel.currentDraft == nil ? 0 : 1)
            + syncStatusViewModel.status.pendingCount
    }

    private var syncTabIcon: String {
        switch syncStatusViewModel.status.state {
        case .localOnly:
            return "externaldrive.badge.person.crop"
        case .syncing:
            return "arrow.triangle.2.circlepath"
        case .healthy:
            return "checkmark.icloud"
        case .needsAttention:
            return "exclamationmark.icloud"
        }
    }
}

#Preview {
    let store = try! RelationshipMemoryStore(inMemory: true)
    let captureViewModel = CaptureFlowViewModel(
        store: store,
        sourceAssetStore: SourceAssetStore(),
        textExtractionService: FixtureTextExtractionService()
    )
    let sessionClient = AuthSessionClient()
    let coordinator = SyncCoordinator(store: store, backend: SyncBackendClientFake())
    let syncViewModel = SyncStatusViewModel(session: sessionClient, store: store, coordinator: coordinator)
    let entitlementViewModel = EntitlementStatusViewModel(session: sessionClient, store: store)

    return RootView(
        launchConfiguration: .preview,
        viewModel: captureViewModel,
        sessionClient: sessionClient,
        syncCoordinator: coordinator,
        syncStatusViewModel: syncViewModel,
        entitlementStatusViewModel: entitlementViewModel
    )
}
