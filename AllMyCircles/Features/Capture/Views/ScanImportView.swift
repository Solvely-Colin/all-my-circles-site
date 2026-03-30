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
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                BentoCard(tone: .accent, prominence: 24) {
                    BentoSectionHeader(
                        eyebrow: eyebrow,
                        title: title,
                        detail: detail
                    )
                    HStack(spacing: 10) {
                        BentoPill(text: "Camera scan", tone: .accent)
                        BentoPill(text: "Auto-extract", tone: .support)
                        BentoPill(text: "Review before save", tone: .warm)
                    }
                }

                if isLoading {
                    BentoCard(tone: .support) {
                        HStack(spacing: 16) {
                            ProgressView()
                                .tint(BentoTheme.accent)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Extracting contact info…")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(BentoTheme.primaryText)
                                Text("Running Vision OCR on the captured image.")
                                    .font(.footnote)
                                    .foregroundStyle(BentoTheme.secondaryText)
                            }
                        }
                    }
                } else {
                    BentoCard(tone: .neutral) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("How it works")
                                .font(.headline)
                                .foregroundStyle(BentoTheme.primaryText)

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
                }

                if let errorMessage {
                    BentoCard(tone: .warning) {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundStyle(BentoTheme.warning)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Extraction issue")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(BentoTheme.primaryText)
                                Text(errorMessage)
                                    .font(.footnote)
                                    .foregroundStyle(BentoTheme.secondaryText)
                                Text("You can still continue to the review step and fill in the details manually.")
                                    .font(.footnote)
                                    .foregroundStyle(BentoTheme.secondaryText)
                            }
                        }
                    }
                }

                Button {
                    if useFixtures {
                        startFixtureImport()
                    } else {
                        showingCamera = true
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: useFixtures ? "doc.badge.arrow.up" : "camera")
                            .font(.headline)
                        Text(scanButtonTitle)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BentoPrimaryButtonStyle())
                .disabled(isLoading)
                .accessibilityIdentifier("scanImportButton")
            }
            .padding(20)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .background(BentoTheme.canvas)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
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
        if useFixtures {
            switch entryPoint {
            case .businessCard: return "Import Business Card Fixture"
            case .eventBadge: return "Import Event Badge Fixture"
            case .quickAdd, .emailSignature, .linkedInURL, .phoneContact: return "Import Fixture"
            }
        }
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
                .foregroundStyle(BentoTheme.accent)
                .frame(width: 24, alignment: .center)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
