import SwiftUI

struct CaptureHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel

    var body: some View {
        List {
            Section("Start capture") {
                NavigationLink("Quick Add") {
                    QuickAddView(viewModel: viewModel)
                }
                .accessibilityIdentifier("quickAddEntryLink")

                NavigationLink("Business Card") {
                    ScanImportView(viewModel: viewModel, entryPoint: .businessCard)
                }
                .accessibilityIdentifier("businessCardEntryLink")

                NavigationLink("Event Badge") {
                    ScanImportView(viewModel: viewModel, entryPoint: .eventBadge)
                }
                .accessibilityIdentifier("eventBadgeEntryLink")
            }

            if let draft = viewModel.currentDraft {
                Section("Draft status") {
                    NavigationLink("Review Current Draft") {
                        DraftReviewView(viewModel: viewModel)
                    }
                    .accessibilityIdentifier("reviewCurrentDraftLink")

                    Text("Entry point: \(draft.captureEntryPoint.rawValue)")
                    Text("Processing: \(draft.processingState.rawValue)")
                    Text("Validation blockers: \(viewModel.diagnostics.validationFailures.map(\.rawValue).joined(separator: ", "))")
                        .accessibilityIdentifier("captureValidationBlockers")
                }
            }
        }
        .navigationTitle("Capture")
    }
}
