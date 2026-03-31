import SwiftUI

struct RootView: View {
    let launchConfiguration: AppLaunchConfiguration
    @Bindable var viewModel: CaptureFlowViewModel
    let sessionClient: AuthSessionClient
    @Bindable var entitlementStatusViewModel: EntitlementStatusViewModel
    @State private var organizationViewModel: PeopleOrganizationViewModel

    init(
        launchConfiguration: AppLaunchConfiguration,
        viewModel: CaptureFlowViewModel,
        sessionClient: AuthSessionClient,
        entitlementStatusViewModel: EntitlementStatusViewModel
    ) {
        self.launchConfiguration = launchConfiguration
        self.viewModel = viewModel
        self.sessionClient = sessionClient
        self.entitlementStatusViewModel = entitlementStatusViewModel
        _organizationViewModel = State(initialValue: PeopleOrganizationViewModel(store: viewModel.store))
    }

    var body: some View {
        TabView {
            NavigationStack {
                HomeStubView()
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }

            NavigationStack {
                CaptureHomeView(viewModel: viewModel, launchConfiguration: launchConfiguration)
            }
            .tabItem {
                Label("Capture", systemImage: "camera")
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
                SearchStubView()
            }
            .tabItem {
                Label("Search", systemImage: "magnifyingglass")
            }
        }
        .task {
            try? viewModel.refreshState()
            try? organizationViewModel.refresh()
            await entitlementStatusViewModel.refresh()
        }
        .task(id: refreshKey) {
            try? viewModel.refreshState()
            try? organizationViewModel.refresh()
            await entitlementStatusViewModel.refresh()
        }
    }

    private var refreshKey: Int {
        viewModel.savedContacts.count
            + (viewModel.currentDraft == nil ? 0 : 1)
    }
}

// MARK: - Stub views (replaced by SOLA-134 and search feature)

private struct HomeStubView: View {
    var body: some View {
        ContentUnavailableView(
            "Home",
            systemImage: "house",
            description: Text("Coming soon.")
        )
        .bentoScreenBackground()
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.large)
    }
}

private struct SearchStubView: View {
    var body: some View {
        ContentUnavailableView(
            "Search",
            systemImage: "magnifyingglass",
            description: Text("Coming soon.")
        )
        .bentoScreenBackground()
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.large)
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
    let entitlementViewModel = EntitlementStatusViewModel(session: sessionClient, store: store)

    return RootView(
        launchConfiguration: .preview,
        viewModel: captureViewModel,
        sessionClient: sessionClient,
        entitlementStatusViewModel: entitlementViewModel
    )
}
