import SwiftUI

struct RootView: View {
    let launchConfiguration: AppLaunchConfiguration
    @Bindable var viewModel: CaptureFlowViewModel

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
                PeopleHomeView(viewModel: viewModel)
            }
            .tabItem {
                Label("People", systemImage: "person.2")
            }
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
