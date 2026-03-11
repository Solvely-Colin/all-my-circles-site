import SwiftUI

struct RootView: View {
    let launchConfiguration: AppLaunchConfiguration
    @Bindable var viewModel: CaptureFlowViewModel
    @State private var organizationViewModel: PeopleOrganizationViewModel

    init(launchConfiguration: AppLaunchConfiguration, viewModel: CaptureFlowViewModel) {
        self.launchConfiguration = launchConfiguration
        self.viewModel = viewModel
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
                    CaptureHomeView(viewModel: viewModel)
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
                PeopleHomeView(viewModel: viewModel, organizationViewModel: organizationViewModel)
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
        }
        .task {
            try? viewModel.refreshState()
            try? organizationViewModel.refresh()
        }
        .task(id: viewModel.savedContacts.count + (viewModel.currentDraft == nil ? 0 : 1)) {
            try? viewModel.refreshState()
            try? organizationViewModel.refresh()
        }
    }
}

#Preview {
    RootView(
        launchConfiguration: .preview,
        viewModel: CaptureFlowViewModel(
            store: try! RelationshipMemoryStore(inMemory: true),
            sourceAssetStore: SourceAssetStore(),
            textExtractionService: FixtureTextExtractionService()
        )
    )
}
