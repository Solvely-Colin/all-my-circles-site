import Foundation
import XCTest
@testable import AllMyCircles

enum TestSupport {
    static func makeLaunchConfiguration(
        resetPersistentStores: Bool = true,
        useFixtureCaptureData: Bool = true,
        uiTestMode: Bool = false,
        syncRuntimeMode: AppLaunchConfiguration.SyncRuntimeMode = .fake,
        entitlementRuntimeMode: AppLaunchConfiguration.EntitlementRuntimeMode = .fake,
        hostedSyncBaseURL: String? = nil,
        hostedSyncUserID: String? = nil,
        hostedSyncBearerToken: String? = nil,
        hostedEntitlementBaseURL: String? = nil,
        hostedEntitlementEndpointPath: String? = nil,
        hostedEntitlementUserID: String? = nil,
        hostedEntitlementBearerToken: String? = nil
    ) -> AppLaunchConfiguration {
        AppLaunchConfiguration(
            resetPersistentStores: resetPersistentStores,
            useFixtureCaptureData: useFixtureCaptureData,
            uiTestMode: uiTestMode,
            uiTestSeedScenario: nil,
            syncRuntimeMode: syncRuntimeMode,
            entitlementRuntimeMode: entitlementRuntimeMode,
            hostedSyncBaseURL: hostedSyncBaseURL,
            hostedSyncUserID: hostedSyncUserID,
            hostedSyncBearerToken: hostedSyncBearerToken,
            hostedEntitlementBaseURL: hostedEntitlementBaseURL,
            hostedEntitlementEndpointPath: hostedEntitlementEndpointPath,
            hostedEntitlementUserID: hostedEntitlementUserID,
            hostedEntitlementBearerToken: hostedEntitlementBearerToken
        )
    }

    static func expectedFailure(
        _ message: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTFail(message, file: file, line: line)
    }
}
