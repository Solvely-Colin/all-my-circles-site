import SwiftUI

struct CaptureHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let launchConfiguration: AppLaunchConfiguration

    var body: some View {
        ScrollView {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.xLarge) {
                heroSection

                BentoSection(title: "Start capture", eyebrow: "Launcher") {
                    VStack(spacing: BentoTheme.Spacing.medium) {
                        primaryEntryLink(
                            title: "Quick Add",
                            subtitle: "Start a manual person draft with encounter details.",
                            systemImage: "square.and.pencil",
                            identifier: "quickAddEntryLink"
                        ) {
                            QuickAddView(viewModel: viewModel)
                        }

                        pairedEntryGrid
                    }
                }
            }
            .padding(BentoTheme.Spacing.large)
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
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
<<<<<<< HEAD
<<<<<<< HEAD
            }
            .padding(20)
>>>>>>> gsd/M002/S04
        }
        .background(BentoTheme.Palette.canvas.ignoresSafeArea())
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

    private var heroSection: some View {
        BentoCard(tone: heroTone, emphasis: true) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                Text("Capture with context, not clutter")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)

                Text(heroSummary)
                    .font(.subheadline)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                if let draft = viewModel.currentDraft {
                    VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                        NavigationLink {
                            DraftReviewView(viewModel: viewModel)
                        } label: {
                            HStack(spacing: BentoTheme.Spacing.small) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Resume current draft")
                                        .font(.headline)
                                    Text(draftHeroSubtitle(for: draft))
                                        .font(.footnote)
                                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                }
                                Spacer()
                                Image(systemName: "arrow.right")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .padding(BentoTheme.Spacing.medium)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(BentoTheme.Palette.elevated, in: RoundedRectangle(cornerRadius: BentoTheme.Radius.medium, style: .continuous))
=======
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
>>>>>>> gsd/M002/S04
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("reviewCurrentDraftLink")

<<<<<<< HEAD
                        if !viewModel.diagnostics.validationFailures.isEmpty {
                            Text("Validation blockers: \(viewModel.diagnostics.validationFailures.map(\.rawValue).joined(separator: ", "))")
                                .font(.caption)
                                .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                .accessibilityIdentifier("captureValidationBlockers")
                        }
                    }
                } else {
                    Text("No unfinished draft is waiting. Start with the path that best matches the source you have.")
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
=======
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
>>>>>>> gsd/M002/S04
                }
            }
            .padding(20)
        }
<<<<<<< HEAD
    }

    private var pairedEntryGrid: some View {
        VStack(spacing: BentoTheme.Spacing.medium) {
            HStack(spacing: BentoTheme.Spacing.medium) {
                compactEntryLink(
                    title: "Email Signature",
                    subtitle: "Paste a signature block for conservative import.",
                    systemImage: "envelope.open",
                    identifier: "emailSignatureEntryLink"
                ) {
                    EmailSignatureImportView(viewModel: viewModel)
                }

                compactEntryLink(
                    title: "LinkedIn URL",
                    subtitle: "Normalize a profile URL into a reviewable draft.",
                    systemImage: "link",
                    identifier: "linkedInURLImportEntryLink"
                ) {
                    LinkedInImportView(viewModel: viewModel)
                }
            }

            HStack(spacing: BentoTheme.Spacing.medium) {
                compactEntryLink(
                    title: "Phone Contacts",
                    subtitle: "Pull from local contacts with source provenance preserved.",
                    systemImage: "person.crop.circle.badge.plus",
                    identifier: "phoneContactsEntryLink"
                ) {
                    PhoneContactImportView(viewModel: viewModel, launchConfiguration: launchConfiguration)
                }

                compactEntryLink(
                    title: "Business Card",
                    subtitle: "Scan a card and review extracted details before save.",
                    systemImage: "menucard",
                    identifier: "businessCardEntryLink"
                ) {
                    ScanImportView(viewModel: viewModel, entryPoint: .businessCard)
                }
            }

            compactEntryLink(
                title: "Event Badge",
                subtitle: "Capture badge details when the moment is fast and noisy.",
                systemImage: "lanyardcard",
                identifier: "eventBadgeEntryLink"
            ) {
                ScanImportView(viewModel: viewModel, entryPoint: .eventBadge)
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
            }
            .padding(20)
        }
    }

    private func primaryEntryLink<Destination: View>(title: String, subtitle: String, systemImage: String, identifier: String, @ViewBuilder destination: @escaping () -> Destination) -> some View {
        NavigationLink(destination: destination) {
            HStack(alignment: .center, spacing: BentoTheme.Spacing.medium) {
                Image(systemName: systemImage)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(BentoTheme.Palette.evergreen)
                    .frame(width: 42, height: 42)
                    .background(BentoTheme.Palette.evergreenSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.Palette.inkPrimary)
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .foregroundStyle(BentoTheme.Palette.inkTertiary)
            }
            .padding(BentoTheme.Spacing.medium)
            .background(BentoTheme.Palette.subtle, in: RoundedRectangle(cornerRadius: BentoTheme.Radius.medium, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }

    private func compactEntryLink<Destination: View>(title: String, subtitle: String, systemImage: String, identifier: String, @ViewBuilder destination: @escaping () -> Destination) -> some View {
        NavigationLink(destination: destination) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                Image(systemName: systemImage)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(BentoTheme.Palette.support)
                    .frame(width: 36, height: 36)
                    .background(BentoTheme.Palette.supportSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                Text(title)
                    .font(.headline)
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                Text("Open")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(BentoTheme.Palette.inkTertiary)
            }
            .frame(maxWidth: .infinity, minHeight: 152, alignment: .leading)
            .padding(BentoTheme.Spacing.medium)
            .background(BentoTheme.Palette.subtle, in: RoundedRectangle(cornerRadius: BentoTheme.Radius.medium, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }

    private var heroSummary: String {
        if let draft = viewModel.currentDraft {
            return "One unfinished draft is still local. Review the current status first, then branch into imports or scans only when you need another source."
        }
        return "Choose one entry point, keep the trust trail intact, and only review one draft at a time."
    }

    private var heroTone: BentoTheme.StatusTone {
        guard let draft = viewModel.currentDraft else { return .active }
        switch draft.processingState {
        case .readyForReview:
            return viewModel.draftValidationResult?.isValid == true ? .success : .warning
        case .blocked, .failed:
            return .danger
        case .processing:
            return .active
        case .finalized:
            return .success
        case .idle:
            return .neutral
        }
    }

    private func draftHeroSubtitle(for draft: ContactDraft) -> String {
        let blockers = viewModel.diagnostics.validationFailures.count
        let blockerSummary = blockers == 0 ? "No blockers" : blockers == 1 ? "1 blocker" : "\(blockers) blockers"
        return "\(draft.captureEntryPoint.rawValue) • \(draft.processingState.rawValue) • \(blockerSummary)"
=======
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
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
    }
}
