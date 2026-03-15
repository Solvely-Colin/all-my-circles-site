import SwiftUI

struct CaptureHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let launchConfiguration: AppLaunchConfiguration

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                BentoCard(tone: .accent, prominence: 24) {
                    BentoSectionHeader(
                        eyebrow: "Capture",
                        title: "Turn fleeting meetings into durable memory",
                        detail: "Capture stays local-first, review stays conservative, and every path preserves the context that makes the relationship matter."
                    )
                    HStack(spacing: 10) {
                        BentoPill(text: "iPhone-led", tone: .accent)
                        BentoPill(text: "Offline first", tone: .support)
                        BentoPill(text: "Trust before save", tone: .warm)
                    }
                }
                .accessibilityIdentifier("captureHomeHeroCard")

                BentoCard(tone: .neutral) {
                    BentoSectionHeader(
                        eyebrow: "Start capture",
                        title: "Choose the fastest entry point",
                        detail: "Each path lands in the same draft-first review flow so source confidence and encounter context stay visible."
                    )

                    VStack(spacing: 12) {
                        captureLink(title: "Quick Add", subtitle: "Fast manual capture for fresh conversations", identifier: "quickAddEntryLink") {
                            QuickAddView(viewModel: viewModel)
                        }
                        captureLink(title: "Email Signature", subtitle: "Normalize a pasted signature into a draft", identifier: "emailSignatureEntryLink") {
                            EmailSignatureImportView(viewModel: viewModel)
                        }
                        captureLink(title: "LinkedIn URL", subtitle: "Preserve canonical profile provenance and review guidance", identifier: "linkedInURLImportEntryLink") {
                            LinkedInImportView(viewModel: viewModel)
                        }
                        captureLink(title: "Phone Contacts", subtitle: "Backfill known people without flattening encounter context", identifier: "phoneContactsEntryLink") {
                            PhoneContactImportView(viewModel: viewModel, launchConfiguration: launchConfiguration)
                        }
                        captureLink(title: "Business Card", subtitle: "Scan a card into the shared fixture-backed review pipeline", identifier: "businessCardEntryLink") {
                            ScanImportView(viewModel: viewModel, entryPoint: .businessCard)
                        }
                        captureLink(title: "Event Badge", subtitle: "Keep event context first-class from the first capture", identifier: "eventBadgeEntryLink") {
                            ScanImportView(viewModel: viewModel, entryPoint: .eventBadge)
                        }
                    }
                }

                if let draft = viewModel.currentDraft {
                    BentoCard(tone: draft.processingState == .blocked ? .warning : .support) {
                        BentoSectionHeader(
                            eyebrow: "Draft status",
                            title: "Current draft stays recoverable",
                            detail: "The draft remains local until required identity and encounter context are present."
                        )

                        NavigationLink {
                            DraftReviewView(viewModel: viewModel)
                        } label: {
                            HStack(alignment: .top, spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Review Current Draft")
                                        .font(.headline)
                                        .foregroundStyle(BentoTheme.primaryText)
                                    Text("Entry point: \(draft.captureEntryPoint.rawValue)")
                                        .font(.subheadline)
                                        .foregroundStyle(BentoTheme.secondaryText)
                                }
                                Spacer()
                                Image(systemName: "arrow.right")
                                    .foregroundStyle(BentoTheme.secondaryText)
                            }
                            .padding(16)
                            .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(BentoTheme.toneStroke(.support), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("reviewCurrentDraftLink")

                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                BentoPill(text: "State: \(draft.processingState.rawValue)", tone: draft.processingState == .blocked ? .warning : .support)
                                if let confidence = draft.confidenceScore {
                                    BentoPill(text: confidence.formatted(.percent.precision(.fractionLength(0))), tone: .accent)
                                }
                            }
                            Text("Validation blockers: \(viewModel.diagnostics.validationFailures.map(\.rawValue).joined(separator: ", "))")
                                .font(.footnote)
                                .foregroundStyle(BentoTheme.secondaryText)
                                .accessibilityIdentifier("captureValidationBlockers")
                        }
                    }
                }
            }
            .padding(20)
        }
        .navigationTitle("Capture")
        .background(BentoTheme.canvas)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
    }

    private func captureLink<Destination: View>(title: String, subtitle: String, identifier: String, @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink {
            destination()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.accent)
            }
            .padding(16)
            .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(BentoTheme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }
}
