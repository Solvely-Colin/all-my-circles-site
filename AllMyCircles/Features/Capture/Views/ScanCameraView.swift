import SwiftUI

struct ScanCameraView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let entryPoint: CaptureEntryPoint
    @Environment(\.dismiss) private var dismiss

    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var shouldNavigateToReview = false

    var body: some View {
        DocumentCameraCoordinator { imageData in
            guard let imageData else {
                dismiss()
                return
            }

            Task {
                isLoading = true
                errorMessage = nil

                do {
                    try await viewModel.startScanImport(entryPoint: entryPoint, imageData: imageData)
                    try? viewModel.refreshState()
                    shouldNavigateToReview = true
                } catch {
                    errorMessage = String(describing: error)
                    shouldNavigateToReview = viewModel.currentDraft != nil
                }

                isLoading = false
            }
        }
        .ignoresSafeArea()
        .navigationDestination(isPresented: $shouldNavigateToReview) {
            DraftReviewView(viewModel: viewModel)
                .onAppear {
                    try? viewModel.refreshState()
                }
        }
    }
}
