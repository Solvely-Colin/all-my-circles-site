import SwiftUI

struct LinkedInImportView: View {
    @Bindable var viewModel: CaptureFlowViewModel

    @State private var url = ""
    @State private var inlineErrorMessage: String?
    @State private var inlineErrorCode: String?
    @State private var shouldNavigateToReview = false

    var body: some View {
        Form {
            Section("Profile URL") {
                TextField("linkedin.com/in/...", text: $url)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .textContentType(.URL)
                    .accessibilityIdentifier("linkedInURLImportField")

                Text("Only LinkedIn profile URLs under /in/ are accepted. Unsupported paths stay visible instead of silently falling back.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Button("Create Draft") {
                do {
                    try viewModel.startLinkedInImport(url: url)
                    inlineErrorMessage = nil
                    inlineErrorCode = nil
                    shouldNavigateToReview = true
                } catch {
                    inlineErrorCode = viewModel.currentDraft?.importErrorCode ?? viewModel.diagnostics.lastErrorCode
                    inlineErrorMessage = linkedInErrorMessage(for: inlineErrorCode)
                }
            }
            .accessibilityIdentifier("linkedInURLCreateDraftButton")

            NavigationLink(isActive: $shouldNavigateToReview) {
                DraftReviewView(viewModel: viewModel)
            } label: {
                EmptyView()
            }
            .hidden()

            if let inlineErrorMessage {
                Text(inlineErrorMessage)
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("linkedInImportErrorMessage")
            }

            if let inlineErrorCode {
                Text(inlineErrorCode)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("linkedInImportErrorCode")
            }
        }
        .navigationTitle("LinkedIn URL")
    }

    private func linkedInErrorMessage(for code: String?) -> String {
        switch code {
        case "unsupported_linkedin_url":
            return "Use a LinkedIn profile URL under /in/."
        default:
            return "This LinkedIn URL could not be imported."
        }
    }
}
