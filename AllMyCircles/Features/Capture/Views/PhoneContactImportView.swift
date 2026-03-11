import Contacts
import SwiftUI

struct PhoneContactImportView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let launchConfiguration: AppLaunchConfiguration

    @State private var permissionState: PhoneContactPermissionState = .notDetermined
    @State private var fixtureContacts: [PhoneContactFixture] = []
    @State private var inlineErrorMessage: String?
    @State private var shouldNavigateToReview = false

    private let contactStore = CNContactStore()

    var body: some View {
        Form {
            permissionSection

            if permissionState == .authorized {
                fixtureContactsSection
            }

            if let inlineErrorMessage {
                Text(inlineErrorMessage)
                    .foregroundStyle(.red)
            }

            NavigationLink(isActive: $shouldNavigateToReview) {
                DraftReviewView(viewModel: viewModel)
            } label: {
                EmptyView()
            }
            .hidden()
        }
        .navigationTitle("Phone Contacts")
        .task {
            await refreshPermissionState()
            loadFixtureContactsIfNeeded()
        }
    }

    @ViewBuilder
    private var permissionSection: some View {
        Section("Access") {
            switch permissionState {
            case .authorized:
                Label("Contacts access ready", systemImage: "checkmark.circle")
                    .foregroundStyle(.green)
                    .accessibilityIdentifier("phoneContactPermissionStatus")
                Text("Imports stay conservative. Sparse contact cards still go through review before save.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            case .notDetermined:
                Text("Contacts access is required to import a device contact into the shared draft review flow.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("phoneContactPermissionMessage")
                Button("Allow Contacts Access") {
                    Task { await requestPermission() }
                }
                .accessibilityIdentifier("phoneContactPermissionRequestButton")
            case .denied, .restricted:
                Text("Contacts access is unavailable. Enable Contacts permission in Settings, or continue with another capture method.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("phoneContactPermissionMessage")
            }
        }
    }

    private var fixtureContactsSection: some View {
        Section("Choose contact") {
            if fixtureContacts.isEmpty {
                Text("No fixture contacts available for import.")
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("phoneContactEmptyState")
            } else {
                ForEach(fixtureContacts) { fixture in
                    Button {
                        do {
                            try viewModel.startPhoneContactImport(contact: fixture.contact, identifier: fixture.identifier)
                            inlineErrorMessage = nil
                            shouldNavigateToReview = true
                        } catch {
                            inlineErrorMessage = String(describing: error)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(fixture.displayName)
                            if !fixture.subtitle.isEmpty {
                                Text(fixture.subtitle)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .accessibilityIdentifier("phoneContactFixtureRow_\(fixture.accessibilitySlug)")
                }
            }
        }
    }

    private func refreshPermissionState() async {
        if launchConfiguration.uiTestMode {
            permissionState = .authorized
            return
        }

        permissionState = PhoneContactPermissionState(from: CNContactStore.authorizationStatus(for: .contacts))
    }

    private func requestPermission() async {
        if launchConfiguration.uiTestMode {
            permissionState = .authorized
            loadFixtureContactsIfNeeded()
            return
        }

        do {
            let granted = try await contactStore.requestAccess(for: .contacts)
            permissionState = granted ? .authorized : .denied
        } catch {
            permissionState = .denied
            inlineErrorMessage = String(describing: error)
        }
    }

    private func loadFixtureContactsIfNeeded() {
        guard launchConfiguration.uiTestMode else { return }
        fixtureContacts = PhoneContactFixture.defaultFixtures
    }
}

private enum PhoneContactPermissionState: Equatable {
    case notDetermined
    case authorized
    case denied
    case restricted

    init(from status: CNAuthorizationStatus) {
        switch status {
        case .notDetermined:
            self = .notDetermined
        case .authorized, .limited:
            self = .authorized
        case .denied:
            self = .denied
        case .restricted:
            self = .restricted
        @unknown default:
            self = .denied
        }
    }
}

private struct PhoneContactFixture: Identifiable {
    let identifier: String
    let contact: CNContact

    var id: String { identifier }

    var displayName: String {
        CNContactFormatter.string(from: contact, style: .fullName) ?? identifier
    }

    var subtitle: String {
        [contact.organizationName, contact.emailAddresses.first?.value as String? ?? contact.phoneNumbers.first?.value.stringValue ?? ""]
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }

    var accessibilitySlug: String {
        displayName.replacingOccurrences(of: " ", with: "-")
    }

    static var defaultFixtures: [PhoneContactFixture] {
        [makePriyaShahFixture()]
    }

    static func makePriyaShahFixture() -> PhoneContactFixture {
        let contact = CNMutableContact()
        contact.givenName = "Priya"
        contact.familyName = "Shah"
        contact.organizationName = "Atlas Bio"
        contact.emailAddresses = [CNLabeledValue(label: CNLabelWork, value: "priya@atlas.bio")]
        return PhoneContactFixture(identifier: "contact-42", contact: contact.copy() as! CNContact)
    }
}
