import SwiftUI

struct ScanImportView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let entryPoint: CaptureEntryPoint

    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var shouldNavigateToReview = false
    @State private var showingCamera = false

    private var useFixtures: Bool {
        AppLaunchConfiguration.current.useFixtureCaptureData
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(eyebrow)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.accent)
                        .textCase(.uppercase)
                    Text(title)
                        .font(.headline)
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        inlineBadge("Camera scan")
                        inlineBadge("Auto-extract")
                        inlineBadge("Review before save")
                    }
                    .padding(.top, 2)
                }
                .padding(.vertical, 4)
            }

            if isLoading {
                Section {
                    HStack(spacing: 16) {
                        ProgressView()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Extracting contact info…")
                                .font(.subheadline.weight(.semibold))
                            Text("Running Vision OCR on the captured image.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            } else {
                Section("How it works") {
                    instructionRow(
                        icon: "camera.viewfinder",
                        title: "Point and scan",
                        detail: "Hold the camera steady over the \(entryPoint == .businessCard ? "card" : "badge"). The app captures a still automatically."
                    )
                    instructionRow(
                        icon: "text.magnifyingglass",
                        title: "Auto-extract",
                        detail: "Vision OCR pulls name, company, email, phone, and context from the image."
                    )
                    instructionRow(
                        icon: "pencil.and.list.clipboard",
                        title: "Review and confirm",
                        detail: "Every extracted field stays editable. Encounter context is required before anything is saved."
                    )
                }
            }

            if let errorMessage {
                Section {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundStyle(.orange)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Extraction issue")
                                .font(.subheadline.weight(.semibold))
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Text("You can still continue to the review step and fill in the details manually.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            Section {
                Button {
                    if useFixtures {
                        startFixtureImport()
                    } else {
                        showingCamera = true
                    }
                } label: {
                    Label(scanButtonTitle, systemImage: "camera")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isLoading)
                .accessibilityIdentifier("scanImportButton")
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $shouldNavigateToReview) {
            DraftReviewView(viewModel: viewModel)
                .onAppear {
                    try? viewModel.refreshState()
                }
        }
        .sheet(isPresented: $showingCamera) {
            ScanCameraView(viewModel: viewModel, entryPoint: entryPoint)
        }
    }

    private func startFixtureImport() {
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

    private var eyebrow: String {
        switch entryPoint {
        case .businessCard: return "Business Card"
        case .eventBadge: return "Event Badge"
        case .quickAdd, .emailSignature, .linkedInURL, .phoneContact: return "Scan"
        }
    }

    private var title: String {
        switch entryPoint {
        case .businessCard: return "Scan a business card"
        case .eventBadge: return "Scan an event badge"
        case .quickAdd, .emailSignature, .linkedInURL, .phoneContact: return "Scan"
        }
    }

    private var detail: String {
        switch entryPoint {
        case .businessCard:
            return "Camera captures the card, Vision extracts the fields, and you review before anything is saved."
        case .eventBadge:
            return "Capture the badge at the event. Event and location context flows into the encounter automatically."
        case .quickAdd, .emailSignature, .linkedInURL, .phoneContact:
            return "Point the camera at the source material to extract contact info."
        }
    }

    private var scanButtonTitle: String {
        switch entryPoint {
        case .businessCard: return "Scan Business Card"
        case .eventBadge: return "Scan Event Badge"
        case .quickAdd, .emailSignature, .linkedInURL, .phoneContact: return "Open Camera"
        }
    }

    private func instructionRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.accent)
                .frame(width: 24, alignment: .center)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 2)
    }

    private func inlineBadge(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppTheme.accent)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(AppTheme.accent.opacity(0.12), in: Capsule())
    }
}
