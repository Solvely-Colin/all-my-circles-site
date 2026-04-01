import SwiftUI

struct PersonDetailView: View {
    let detail: PersonDetailSnapshot
    var organizationViewModel: PeopleOrganizationViewModel?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                heroHeader
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 24)

                if hasContactMethods {
                    contactMethodsSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                }

                if !detail.circleNames.isEmpty || !(organizationViewModel == nil) {
                    circlesSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                }

                if !detail.encounterTimeline.isEmpty {
                    encounterTimelineSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                }

                if !detail.contact.notes.isEmpty {
                    notesSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                }

                if let mergeOutcome = detail.mergeOutcomeSummary {
                    mergeSection(mergeOutcome)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                }
            }
        }
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
        .navigationTitle(detail.contact.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("personDetailView")
    }

    // MARK: - Hero header

    private var heroHeader: some View {
        HStack(alignment: .center, spacing: 16) {
            avatarView(size: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text(detail.contact.displayName)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(BentoTheme.primaryText)
                    .accessibilityIdentifier("personDetailName")

                if !detail.contact.roleTitle.isEmpty || !detail.contact.organizationName.isEmpty {
                    let subtitle = [detail.contact.roleTitle, detail.contact.organizationName]
                        .filter { !$0.isEmpty }
                        .joined(separator: " · ")
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(BentoTheme.secondaryText)
                        .accessibilityIdentifier("personDetailIdentityHeroCard")
                }
            }

            Spacer()
        }
    }

    // MARK: - Contact methods

    private var hasContactMethods: Bool {
        !detail.contact.emailAddress.isEmpty
            || !detail.contact.phoneNumber.isEmpty
            || !detail.contact.linkedInURL.isEmpty
    }

    private var contactMethodsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionLabel("Contact")

            VStack(alignment: .leading, spacing: 1) {
                if !detail.contact.emailAddress.isEmpty {
                    contactMethodRow(
                        icon: "envelope",
                        label: detail.contact.emailAddress,
                        url: URL(string: "mailto:\(detail.contact.emailAddress)"),
                        identifier: "personDetailEmail"
                    )
                    if !detail.contact.phoneNumber.isEmpty || !detail.contact.linkedInURL.isEmpty {
                        rowDivider
                    }
                }
                if !detail.contact.phoneNumber.isEmpty {
                    contactMethodRow(
                        icon: "phone",
                        label: detail.contact.phoneNumber,
                        url: URL(string: "tel:\(detail.contact.phoneNumber.replacingOccurrences(of: " ", with: ""))"),
                        identifier: "personDetailPhone"
                    )
                    if !detail.contact.linkedInURL.isEmpty {
                        rowDivider
                    }
                }
                if !detail.contact.linkedInURL.isEmpty {
                    contactMethodRow(
                        icon: "link",
                        label: "LinkedIn",
                        url: URL(string: detail.contact.linkedInURL),
                        identifier: "personDetailLinkedIn"
                    )
                }
            }
            .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(BentoTheme.border, lineWidth: 0.5)
            )
        }
    }

    private func contactMethodRow(icon: String, label: String, url: URL?, identifier: String) -> some View {
        Group {
            if let url {
                Link(destination: url) {
                    contactMethodContent(icon: icon, label: label)
                        .foregroundStyle(BentoTheme.accent)
                }
            } else {
                contactMethodContent(icon: icon, label: label)
                    .foregroundStyle(BentoTheme.primaryText)
            }
        }
        .accessibilityIdentifier(identifier)
    }

    private func contactMethodContent(icon: String, label: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline)
                .frame(width: 20)
            Text(label)
                .font(.subheadline)
                .lineLimit(1)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    // MARK: - Circles

    private var circlesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Circles")

            if detail.membershipOptions.isEmpty && detail.circleNames.isEmpty {
                Text("Not in any circles yet")
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.tertiaryText)
            } else if let organizationViewModel, !detail.membershipOptions.isEmpty {
                // Editable circle toggles
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(detail.membershipOptions) { option in
                        let isMember = membershipBinding(for: option).wrappedValue

                        Button {
                            try? organizationViewModel.toggleMembership(contactID: detail.contact.id, circleID: option.id)
                        } label: {
                            HStack(spacing: 6) {
                                if !option.emoji.isEmpty {
                                    Text(option.emoji).font(.caption)
                                }
                                Text(option.name)
                                    .font(.caption.weight(.medium))
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                            .background(
                                isMember ? BentoTheme.accentSoft : BentoTheme.elevated,
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                            )
                            .foregroundStyle(isMember ? BentoTheme.accent : BentoTheme.secondaryText)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(isMember ? BentoTheme.toneStroke(.accent) : BentoTheme.border, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("personDetailMembershipToggle_\(option.name.lowercased().replacingOccurrences(of: " ", with: "-"))")
                    }
                }
                .accessibilityIdentifier("personDetailCircleMembershipsValue")
            } else {
                // Read-only chips
                FlowLayout(spacing: 8) {
                    ForEach(detail.circleNames, id: \.self) { name in
                        Text(name)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(BentoTheme.accentSoft, in: Capsule())
                            .foregroundStyle(BentoTheme.accent)
                    }
                }
                .accessibilityIdentifier("personDetailCircleMembershipsValue")
            }
        }
    }

    // MARK: - Encounter timeline

    private var encounterTimelineSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Encounters")
                .accessibilityIdentifier("personDetailEncounterHistorySection")

            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(detail.encounterTimeline.enumerated()), id: \.element.id) { index, encounter in
                    HStack(alignment: .top, spacing: 12) {
                        // Timeline spine
                        VStack(spacing: 0) {
                            Circle()
                                .fill(BentoTheme.accent.opacity(0.5))
                                .frame(width: 8, height: 8)
                                .padding(.top, 6)
                            if index < detail.encounterTimeline.count - 1 {
                                Rectangle()
                                    .fill(BentoTheme.border)
                                    .frame(width: 1)
                                    .padding(.vertical, 2)
                            }
                        }
                        .frame(width: 8)

                        // Content
                        VStack(alignment: .leading, spacing: 4) {
                            if !encounter.eventName.isEmpty {
                                Text(encounter.eventName)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(BentoTheme.primaryText)
                            }

                            let meta = [
                                encounter.locationName,
                                encounter.occurredAt.map { $0.formatted(date: .abbreviated, time: .omitted) }
                            ]
                            .compactMap { $0 }
                            .filter { !$0.isEmpty }
                            .joined(separator: " · ")

                            if !meta.isEmpty {
                                Text(meta)
                                    .font(.caption)
                                    .foregroundStyle(BentoTheme.secondaryText)
                            }

                            if !encounter.notes.isEmpty {
                                Text(encounter.notes)
                                    .font(.subheadline)
                                    .foregroundStyle(BentoTheme.primaryText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            if let linkedEvent = encounter.linkedEventName, !linkedEvent.isEmpty {
                                Label(linkedEvent, systemImage: "calendar")
                                    .font(.caption)
                                    .foregroundStyle(BentoTheme.support)
                                    .accessibilityIdentifier("personDetailLinkedEvent_\(index)")
                            }
                        }
                        .padding(.bottom, index < detail.encounterTimeline.count - 1 ? 16 : 0)
                    }
                    .accessibilityIdentifier("personDetailEncounterRow_\(index)")
                }
            }
        }
    }

    // MARK: - Notes

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Notes")
            Text(detail.contact.notes)
                .font(.subheadline)
                .foregroundStyle(BentoTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Merge outcome (subtle)

    private func mergeSection(_ outcome: MergeOutcomeSummary) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel(outcome.title)
            HStack(spacing: 8) {
                Text(outcome.outcomeLabel)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(BentoTheme.warmSoft, in: Capsule())
                    .foregroundStyle(BentoTheme.warm)
                    .accessibilityIdentifier("personDetailMergeOutcome")
            }
            Text(outcome.message)
                .font(.footnote)
                .foregroundStyle(BentoTheme.secondaryText)
                .accessibilityIdentifier("personDetailMergeMessage")
        }
    }

    // MARK: - Shared components

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(BentoTheme.tertiaryText)
            .textCase(.uppercase)
            .tracking(0.6)
    }

    private var rowDivider: some View {
        Divider().padding(.leading, 48)
    }

    private func avatarView(size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(BentoTheme.accentSoft)
                .frame(width: size, height: size)
            Text(detail.contact.initials)
                .font(size >= 48 ? .title3.weight(.semibold) : .footnote.weight(.semibold))
                .foregroundStyle(BentoTheme.accent)
        }
    }

    // MARK: - Membership binding

    private func membershipBinding(for option: CircleMembershipOption) -> Binding<Bool> {
        Binding(
            get: {
                organizationViewModel?
                    .personDetail(for: detail.contact.id)?
                    .membershipOptions
                    .first(where: { $0.id == option.id })?
                    .isMember ?? option.isMember
            },
            set: { _ in
                try? organizationViewModel?.toggleMembership(contactID: detail.contact.id, circleID: option.id)
            }
        )
    }
}

// MARK: - Contact display extensions

private extension Contact {
    var displayName: String {
        if !fullName.trimmingCharacters(in: .whitespaces).isEmpty { return fullName }
        let parts = [givenName, familyName].filter { !$0.isEmpty }
        if !parts.isEmpty { return parts.joined(separator: " ") }
        return organizationName.isEmpty ? "Unknown" : organizationName
    }

    var initials: String {
        let name = displayName
        let words = name.split(separator: " ").prefix(2)
        return words.compactMap { $0.first.map(String.init) }.joined().uppercased()
    }
}

// MARK: - FlowLayout (wrapping chips)

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
