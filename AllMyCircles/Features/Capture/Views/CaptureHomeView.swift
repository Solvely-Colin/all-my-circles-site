import SwiftUI

struct CaptureHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let launchConfiguration: AppLaunchConfiguration

    var body: some View {
        ScrollView {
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
        }
        .background(BentoTheme.Palette.canvas.ignoresSafeArea())
        .navigationTitle("Capture")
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
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("reviewCurrentDraftLink")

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
                }
            }
        }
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
            }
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
    }
}
