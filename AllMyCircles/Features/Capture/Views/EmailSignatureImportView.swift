import SwiftUI

struct EmailSignatureImportView: View {
    @Bindable var viewModel: CaptureFlowViewModel

    @State private var signature = ""
    @State private var errorMessage: String?
    @State private var shouldNavigateToReview = false

    var body: some View {
        Form {
            Section("Paste signature") {
                TextEditor(text: $signature)
                    .frame(minHeight: 180)
                    .accessibilityIdentifier("emailSignatureInputField")

                Text("Paste the block exactly as it appears. We keep weak parses visible so you can finish the draft manually.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Button("Create Draft") {
                do {
                    try viewModel.startEmailSignatureImport(signature: signature)
                    errorMessage = nil
                    shouldNavigateToReview = true
                } catch {
                    errorMessage = String(describing: error)
                }
            }
            .accessibilityIdentifier("emailSignatureCreateDraftButton")

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(BentoTheme.danger)
            }
        }
        .navigationTitle("Email Signature")
        .navigationDestination(isPresented: $shouldNavigateToReview) {
            DraftReviewView(viewModel: viewModel)
        }
    }
}
