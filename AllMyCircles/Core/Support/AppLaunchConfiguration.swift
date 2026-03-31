import Foundation

struct AppLaunchConfiguration: Equatable {
    enum UITestSeedScenario: String, Equatable {
        case circlesAndHistory
        case contextualRecall
        case ambiguousMatchReview
        case syncLocalOnly
        case syncHealthy
        case syncNeedsAttention
        case entitlementFreeAtLimit
        case entitlementPaid
        case entitlementStale

        var prefersInMemoryStore: Bool {
            switch self {
            case .entitlementFreeAtLimit, .entitlementPaid, .entitlementStale:
                return true
            case .circlesAndHistory, .contextualRecall, .ambiguousMatchReview, .syncLocalOnly, .syncHealthy, .syncNeedsAttention:
                return false
            }
        }
    }

    enum SyncRuntimeMode: String, Equatable {
        case fake
        case live
    }

    enum EntitlementRuntimeMode: String, Equatable {
        case fake
        case live
    }

    let resetPersistentStores: Bool
    let useFixtureCaptureData: Bool
    let uiTestMode: Bool
    let uiTestSeedScenario: UITestSeedScenario?
    let syncRuntimeMode: SyncRuntimeMode
    let entitlementRuntimeMode: EntitlementRuntimeMode
    let hostedSyncBaseURL: String?
    let hostedSyncUserID: String?
    let hostedSyncBearerToken: String?
    let hostedEntitlementBaseURL: String?
    let hostedEntitlementEndpointPath: String?
    let hostedEntitlementUserID: String?
    let hostedEntitlementBearerToken: String?

    static let preview = AppLaunchConfiguration(
        resetPersistentStores: true,
        useFixtureCaptureData: true,
        uiTestMode: true,
        uiTestSeedScenario: nil,
        syncRuntimeMode: .fake,
        entitlementRuntimeMode: .fake,
        hostedSyncBaseURL: nil,
        hostedSyncUserID: nil,
        hostedSyncBearerToken: nil,
        hostedEntitlementBaseURL: nil,
        hostedEntitlementEndpointPath: nil,
        hostedEntitlementUserID: nil,
        hostedEntitlementBearerToken: nil
    )

    static var current: AppLaunchConfiguration {
        let processInfo = ProcessInfo.processInfo
        let arguments = processInfo.arguments
        let environment = processInfo.environment
        let seedIndex = arguments.firstIndex(of: "-AMCUITestSeedScenario")
        let seedScenario: UITestSeedScenario?
        if let seedIndex, arguments.indices.contains(seedIndex + 1) {
            seedScenario = UITestSeedScenario(rawValue: arguments[seedIndex + 1])
        } else {
            seedScenario = nil
        }

        let runtimeValue = environment["AMC_SYNC_RUNTIME"]?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let syncRuntimeMode = SyncRuntimeMode(rawValue: runtimeValue ?? "") ?? .fake
        let entitlementRuntimeValue = environment["AMC_ENTITLEMENT_RUNTIME"]?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let entitlementRuntimeMode = EntitlementRuntimeMode(rawValue: entitlementRuntimeValue ?? runtimeValue ?? "") ?? .fake

        return AppLaunchConfiguration(
            resetPersistentStores: arguments.contains("-AMCResetPersistentStores"),
            useFixtureCaptureData: arguments.contains("-AMCUseFixtureCaptureData"),
            uiTestMode: arguments.contains("-AMCUITestMode"),
            uiTestSeedScenario: seedScenario,
            syncRuntimeMode: syncRuntimeMode,
            entitlementRuntimeMode: entitlementRuntimeMode,
            hostedSyncBaseURL: environment["AMC_HOSTED_SYNC_BASE_URL"],
            hostedSyncUserID: environment["AMC_HOSTED_SYNC_USER_ID"],
            hostedSyncBearerToken: environment["AMC_HOSTED_SYNC_BEARER_TOKEN"],
            hostedEntitlementBaseURL: environment["AMC_HOSTED_ENTITLEMENT_BASE_URL"],
            hostedEntitlementEndpointPath: environment["AMC_HOSTED_ENTITLEMENT_ENDPOINT_PATH"],
            hostedEntitlementUserID: environment["AMC_HOSTED_ENTITLEMENT_USER_ID"],
            hostedEntitlementBearerToken: environment["AMC_HOSTED_ENTITLEMENT_BEARER_TOKEN"]
        )
    }

    var hostedEntitlementRuntimeConfiguration: HostedEntitlementRuntimeConfiguration? {
        guard entitlementRuntimeMode == .live,
              let userID = hostedEntitlementUserID?.trimmingCharacters(in: .whitespacesAndNewlines),
              userID.isEmpty == false,
              let baseURL = resolvedHostedEntitlementBaseURL else {
            return nil
        }

        let token = hostedEntitlementBearerToken?.trimmingCharacters(in: .whitespacesAndNewlines)
        return HostedEntitlementRuntimeConfiguration(
            baseURL: baseURL,
            userID: userID,
            bearerToken: (token?.isEmpty == false) ? token : nil,
            endpointPath: hostedEntitlementEndpointPath?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
                ? hostedEntitlementEndpointPath!.trimmingCharacters(in: .whitespacesAndNewlines)
                : "/entitlement_snapshot_projection"
        )
    }

    var prefersInMemoryStoreForUITests: Bool {
        uiTestMode && (uiTestSeedScenario?.prefersInMemoryStore ?? false)
    }

    private var resolvedHostedEntitlementBaseURL: URL? {
        let candidate = hostedEntitlementBaseURL?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard candidate.isEmpty == false else { return nil }
        return URL(string: candidate)
    }
}
