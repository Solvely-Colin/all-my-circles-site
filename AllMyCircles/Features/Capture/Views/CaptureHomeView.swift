import SwiftUI

struct CaptureHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let launchConfiguration: AppLaunchConfiguration

    var body: some View {
        List {
            if let draft = viewModel.currentDraft {
                Section("Draft in progress") {
                    NavigationLink {
                        DraftReviewView(viewModel: viewModel)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(draftTitle(for: draft))
                                .font(.body)
                            Text("Entry point: \(draft.captureEntryPoint.rawValue)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                    .accessibilityIdentifier("reviewCurrentDraftLink")
                }
            }

            Section("Capture") {
                captureRow(
                    title: "Quick Add",
                    subtitle: "Fast manual capture for fresh conversations",
                    identifier: "quickAddEntryLink"
                ) {
                    QuickAddView(viewModel: viewModel)
                }
                captureRow(
                    title: "Email Signature",
                    subtitle: "Normalize a pasted signature into a draft",
                    identifier: "emailSignatureEntryLink"
                ) {
                    EmailSignatureImportView(viewModel: viewModel)
                }
                captureRow(
                    title: "LinkedIn URL",
                    subtitle: "Preserve canonical profile provenance and review guidance",
                    identifier: "linkedInURLImportEntryLink"
                ) {
                    LinkedInImportView(viewModel: viewModel)
                }
                captureRow(
                    title: "Phone Contacts",
                    subtitle: "Backfill known people without flattening encounter context",
                    identifier: "phoneContactsEntryLink"
                ) {
                    PhoneContactImportView(viewModel: viewModel, launchConfiguration: launchConfiguration)
                }
                captureRow(
                    title: "Business Card",
                    subtitle: "Scan a card — Vision extracts the fields, you review before saving",
                    identifier: "businessCardEntryLink"
                ) {
                    ScanImportView(viewModel: viewModel, entryPoint: .businessCard)
                }
                captureRow(
                    title: "Event Badge",
                    subtitle: "Keep event context first-class from the first capture",
                    identifier: "eventBadgeEntryLink"
                ) {
                    ScanImportView(viewModel: viewModel, entryPoint: .eventBadge)
                }
            }
            .accessibilityIdentifier("captureHomeHeroCard")
        }
        .navigationTitle("Capture")
    }

    private func captureRow<Destination: View>(
        title: String,
        subtitle: String,
        identifier: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 2)
        }
        .accessibilityIdentifier(identifier)
    }

    private func draftTitle(for draft: ContactDraft) -> String {
        if !draft.trimmedFullName.isEmpty { return draft.trimmedFullName }
        if !draft.trimmedOrganizationName.isEmpty { return draft.trimmedOrganizationName }
        return "Unfinished Draft"
    }
}
