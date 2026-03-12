import SwiftUI

struct PersonDetailView: View {
    let detail: PersonDetailSnapshot
    var organizationViewModel: PeopleOrganizationViewModel?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.xLarge) {
                heroSection
                identitySection
                membershipSection
                encounterSection

                if let mergeOutcomeSummary = detail.mergeOutcomeSummary {
                    mergeSection(mergeOutcomeSummary)
                }

                if detail.sourceCaptureSummaries.isEmpty == false {
                    sourceSection
                }
            }
            .padding(BentoTheme.Spacing.large)
        }
        .background(BentoTheme.Palette.canvas.ignoresSafeArea())
        .navigationTitle(detail.contact.fullName)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("personDetailView")
    }

    private var heroSection: some View {
        BentoCard(tone: heroTone, emphasis: true) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                Text(detail.contact.fullName)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                    .accessibilityIdentifier("personDetailName")

                Text(heroSummary)
                    .font(.subheadline)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: BentoTheme.Spacing.small) {
                    badge(title: detail.circleNames.isEmpty ? "No circles" : "\(detail.circleNames.count) circles", tone: .active)
                    badge(title: encounterCountLabel, tone: .success)
                    if detail.mergeOutcomeSummary != nil {
                        badge(title: "Merge history", tone: .warning)
                    }
                }
            }
        }
    }

    private var identitySection: some View {
        BentoSection(title: "Identity", eyebrow: "Authoritative fields") {
            detailField("Full name", value: detail.contact.fullName, identifier: "personDetailName")
            detailField("Organization", value: detail.contact.organizationName)
            detailField("Role", value: detail.contact.roleTitle)
            detailField("Email", value: detail.contact.emailAddress)
            detailField("Phone", value: detail.contact.phoneNumber)
            detailField("LinkedIn", value: detail.contact.linkedInURL)
            detailField("Notes", value: detail.contact.notes)
        }
    }

    private var membershipSection: some View {
        BentoSection(title: "Circle memberships", eyebrow: "Current grouping") {
            detailField(
                "Circles",
                value: detail.circleNames.isEmpty ? "None" : detail.circleNames.joined(separator: ", "),
                identifier: "personDetailCircleMembershipsValue"
            )

            if let organizationViewModel, !detail.membershipOptions.isEmpty {
                VStack(spacing: BentoTheme.Spacing.small) {
                    ForEach(detail.membershipOptions) { option in
                        BentoFieldSurface {
                            Toggle(isOn: membershipBinding(for: option)) {
                                Text([option.emoji, option.name].filter { !$0.isEmpty }.joined(separator: " "))
                                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                            }
                            .toggleStyle(.switch)
                            .tint(BentoTheme.Palette.evergreen)
                            .accessibilityIdentifier("personDetailMembershipToggle_\(option.name.replacingOccurrences(of: " ", with: "-").lowercased())")
                        }
                    }
                }
            }
        }
    }

    private var encounterSection: some View {
        BentoSection(title: "Encounter history", eyebrow: "Timeline") {
            if detail.encounterTimeline.isEmpty {
                Text("No encounters recorded yet")
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
            } else {
                if let firstEventName = detail.encounterTimeline.first?.eventName, !firstEventName.isEmpty {
                    Text(firstEventName)
                        .font(.caption2)
                        .foregroundStyle(.clear)
                        .accessibilityIdentifier("personDetailEvent")
                        .accessibilityHidden(true)
                }
                VStack(spacing: BentoTheme.Spacing.medium) {
                    ForEach(Array(detail.encounterTimeline.enumerated()), id: \.element.id) { index, encounter in
                        BentoCard(tone: .neutral) {
                            VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                                if !encounter.eventName.isEmpty {
                                    Text(encounter.eventName)
                                        .font(.headline)
                                        .foregroundStyle(BentoTheme.Palette.inkPrimary)
                                }
                                let supporting = [encounter.locationName, encounter.occurredAt.map { $0.formatted(date: .abbreviated, time: .omitted) }]
                                    .compactMap { $0 }
                                    .filter { !$0.isEmpty }
                                    .joined(separator: " • ")
                                if !supporting.isEmpty {
                                    Text(supporting)
                                        .font(.caption)
                                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                }
                                if !encounter.notes.isEmpty {
                                    Text(encounter.notes)
                                        .font(.body)
                                        .foregroundStyle(BentoTheme.Palette.inkPrimary)
                                }
                                if let linkedEventName = encounter.linkedEventName, !linkedEventName.isEmpty {
                                    detailField("Linked event", value: linkedEventName, identifier: "personDetailLinkedEvent_\(index)")
                                }
                                if encounter.sourceLabels.isEmpty == false {
                                    detailField(
                                        encounter.sourceLabels.count > 1 ? "Sources" : "Source",
                                        value: encounter.sourceLabels.joined(separator: " • "),
                                        identifier: "personDetailSource_\(index)"
                                    )
                                } else if let sourceLabel = encounter.sourceLabel, !sourceLabel.isEmpty {
                                    detailField("Source", value: sourceLabel, identifier: "personDetailSource_\(index)")
                                }
                            }
                        }
                        .accessibilityIdentifier("personDetailEncounterRow_\(index)")
                    }
                }
            }
        }
    }

    private func mergeSection(_ mergeOutcomeSummary: MergeOutcomeSummary) -> some View {
        BentoSection(title: mergeOutcomeSummary.title, eyebrow: "Merge continuity") {
            detailField("Outcome", value: mergeOutcomeSummary.outcomeLabel, identifier: "personDetailMergeOutcome")
            detailField("Details", value: mergeOutcomeSummary.message, identifier: "personDetailMergeMessage")
        }
    }

    private var sourceSection: some View {
        BentoSection(title: "Source captures", eyebrow: "Imported truth") {
            VStack(spacing: BentoTheme.Spacing.medium) {
                ForEach(Array(detail.sourceCaptureSummaries.enumerated()), id: \.element.id) { index, sourceCapture in
                    BentoCard(tone: sourceCapture.diagnosticsSummary == nil ? .active : .warning) {
                        VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                            detailField("Kind", value: sourceCapture.label, identifier: "personDetailSourceKind_\(index)")
                            detailField("Original file", value: sourceCapture.originalFilename, identifier: "personDetailSourceFile_\(index)")
                            if let confidenceSummary = sourceCapture.confidenceSummary {
                                detailField("Trust", value: confidenceSummary, identifier: "personDetailSourceConfidence_\(index)")
                            }
                            if let diagnosticsSummary = sourceCapture.diagnosticsSummary {
                                detailField("Diagnostics", value: diagnosticsSummary, identifier: "personDetailSourceDiagnostics_\(index)")
                            }
                        }
                    }
                    .accessibilityIdentifier("personDetailSourceCaptureRow_\(index)")
                }
            }
        }
    }

    private func membershipBinding(for option: CircleMembershipOption) -> Binding<Bool> {
        Binding(
            get: {
                organizationViewModel?.personDetail(for: detail.contact.id)?.membershipOptions.first(where: { $0.id == option.id })?.isMember ?? option.isMember
            },
            set: { _ in
                try? organizationViewModel?.toggleMembership(contactID: detail.contact.id, circleID: option.id)
            }
        )
    }

    @ViewBuilder
    private func detailField(_ title: String, value: String, identifier: String? = nil) -> some View {
        if !value.isEmpty {
            BentoFieldSurface {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    Text(value)
                        .font(.body)
                        .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        .accessibilityIdentifier(identifier ?? "")
                }
            }
        }
    }

    private var encounterCountLabel: String {
        let count = detail.encounterTimeline.count
        return count == 1 ? "1 encounter" : "\(count) encounters"
    }

    private var heroSummary: String {
        if let mergeOutcomeSummary = detail.mergeOutcomeSummary {
            return "\(mergeOutcomeSummary.outcomeLabel) remains visible here alongside the saved encounter and source continuity surfaces."
        }
        return "Review the saved detail snapshot, encounter timeline, and source continuity without leaving this screen."
    }

    private var heroTone: BentoTheme.StatusTone {
        detail.mergeOutcomeSummary == nil ? .active : .warning
    }

    private func badge(title: String, tone: BentoTheme.StatusTone) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tone.tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(tone.fill, in: Capsule())
    }
}
