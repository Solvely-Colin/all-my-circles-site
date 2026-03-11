import SwiftUI

@main
struct AllMyCirclesApp: App {
    @State private var launchConfiguration = AppLaunchConfiguration.current
    @State private var viewModel: CaptureFlowViewModel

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

        try? viewModel.refreshState()
    }

    var body: some Scene {
        WindowGroup {
            RootView(launchConfiguration: launchConfiguration, viewModel: viewModel)
        }
    }
}
