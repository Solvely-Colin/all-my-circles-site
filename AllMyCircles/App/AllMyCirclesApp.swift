import SwiftUI

@main
struct AllMyCirclesApp: App {
    @State private var launchConfiguration = AppLaunchConfiguration.current
    @State private var viewModel: CaptureFlowViewModel

    init() {
        let launchConfiguration = AppLaunchConfiguration.current
        let store = try! RelationshipMemoryStore(inMemory: false, resetOnLaunch: launchConfiguration.resetPersistentStores)
        let extractionService: TextExtractionServicing = launchConfiguration.useFixtureCaptureData
            ? FixtureTextExtractionService()
            : FixtureTextExtractionService()
        _launchConfiguration = State(initialValue: launchConfiguration)
        _viewModel = State(initialValue: CaptureFlowViewModel(
            store: store,
            sourceAssetStore: SourceAssetStore(),
            textExtractionService: extractionService
        ))
    }

    var body: some Scene {
        WindowGroup {
            RootView(launchConfiguration: launchConfiguration, viewModel: viewModel)
        }
    }
}
