import SwiftUI

struct ScanImportView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let entryPoint: CaptureEntryPoint

    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var shouldNavigateToReview = false

    var body: some View {
        Form {
            Button(scanButtonTitle) {
                Task {
                    isLoading = true
                    errorMessage = nil

                    let importTask = Task {
                        try await viewModel.startScanImport(entryPoint: entryPoint)
                    }

                    for _ in 0..<20 {
                        if viewModel.currentDraft != nil { break }
                        await Task.yield()
                    }

                    if viewModel.currentDraft != nil {
                        try? viewModel.refreshState()
                        shouldNavigateToReview = true
                    }

                    do {
                        try await importTask.value
                        try? viewModel.refreshState()
                    } catch {
                        errorMessage = String(describing: error)
                        shouldNavigateToReview = viewModel.currentDraft != nil
                    }

                    isLoading = false
                }
            }
            .disabled(isLoading)
            .accessibilityIdentifier("scanImportButton")

            NavigationLink(isActive: $shouldNavigateToReview) {
                DraftReviewView(viewModel: viewModel)
                    .onAppear {
                        try? viewModel.refreshState()
                    }
            } label: {
                EmptyView()
            }
            .hidden()

            if let draft = viewModel.currentDraft {
                Section("Draft") {
                    Text(draft.fullName.isEmpty ? "No extracted name" : draft.fullName)
                    Text("State: \(draft.processingState.rawValue)")
                    Text("Phases: \(viewModel.diagnostics.phases.joined(separator: ", "))")
                    if let source = draft.sourceCaptures.first {
                        Text("Asset: \(source.originalFilename)")
                        Text("Confidence: \(source.confidenceScore?.formatted(.number.precision(.fractionLength(2))) ?? "n/a")")
                    }
                }
            }

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
            }
        }
        .navigationTitle(title)
    }

    private var title: String {
        switch entryPoint {
        case .businessCard:
            return "Business Card"
        case .eventBadge:
            return "Event Badge"
        case .quickAdd, .emailSignature, .linkedInURL, .phoneContact:
            return "Scan"
        }
    }

    private var scanButtonTitle: String {
        switch entryPoint {
        case .businessCard:
            return "Import Business Card Fixture"
        case .eventBadge:
            return "Import Event Badge Fixture"
        case .quickAdd, .emailSignature, .linkedInURL, .phoneContact:
            return "Import"
        }
    }
}
