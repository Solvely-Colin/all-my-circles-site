import SwiftUI

struct PersonDetailView: View {
    let detail: PersonDetailSnapshot
    var organizationViewModel: PeopleOrganizationViewModel?

    var body: some View {
        List {
            // Hero header
            Section {
                heroHeader
            }
            .listRowBackground(Color(.systemGroupedBackground))
            .listRowInsets(EdgeInsets())

            // Circle badges
            let memberships = detail.membershipOptions.filter(\.isMember)
            if !memberships.isEmpty {
                Section {
                    circlesBadges(memberships)
                }
                .listRowBackground(Color(.secondarySystemGroupedBackground))
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            }

            // Contact fields
            contactFieldsSection

            // Encounter timeline
            Section {
                if detail.encounterTimeline.isEmpty {
                    Text("No encounters recorded yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 4)
                } else {
                    ForEach(Array(detail.encounterTimeline.enumerated()), id: \.element.id) { index, encounter in
                        encounterCard(encounter, index: index)
                    }
                }
            } header: {
                Text("Encounters")
                    .accessibilityIdentifier("personDetailEncounterHistorySection")
            }

            // Circle membership toggles
            if organizationViewModel != nil && !detail.membershipOptions.isEmpty {
                Section("Add to Circle") {
                    ForEach(detail.membershipOptions) { option in
                        Toggle(isOn: membershipBinding(for: option)) {
                            Text([option.emoji, option.name].filter { !$0.isEmpty }.joined(separator: " "))
                        }
                        .accessibilityIdentifier("personDetailMembershipToggle_\(option.name.replacingOccurrences(of: " ", with: "-").lowercased())")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(detail.contact.fullName)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("personDetailView")
    }

    // MARK: - Hero header

    private var heroHeader: some View {
        VStack(spacing: 12) {
            initialsAvatar(name: detail.contact.fullName, size: 80)

            VStack(spacing: 4) {
                Text(detail.contact.fullName)
                    .font(.title2.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("personDetailName")

                let subtitle = [detail.contact.roleTitle, detail.contact.organizationName]
                    .filter { !$0.isEmpty }
                    .joined(separator: " · ")
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 16)
        .accessibilityIdentifier("personDetailIdentityHeroCard")
    }

    // MARK: - Circle badges

    private func circlesBadges(_ memberships: [CircleMembershipOption]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(memberships) { option in
                    HStack(spacing: 4) {
                        if !option.emoji.isEmpty {
                            Text(option.emoji)
                                .font(.caption)
                        }
                        Text(option.name)
                            .font(.subheadline.weight(.medium))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppTheme.accent.opacity(0.1), in: Capsule())
                    .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .accessibilityIdentifier("personDetailCircleMembershipsValue")
    }

    // MARK: - Contact fields

    @ViewBuilder
    private var contactFieldsSection: some View {
        let fields: [(String, String, String)] = [
            ("Email", detail.contact.emailAddress, "personDetailEmail"),
            ("Phone", detail.contact.phoneNumber, "personDetailPhone"),
            ("LinkedIn", detail.contact.linkedInURL, "personDetailLinkedIn"),
            ("Notes", detail.contact.notes, "personDetailNotes"),
        ].filter { !$0.1.isEmpty }

        if !fields.isEmpty {
            Section("Contact") {
                ForEach(fields, id: \.0) { title, value, identifier in
                    detailRow(title, value: value, identifier: identifier)
                }
            }
        }
    }

    // MARK: - Encounter card

    private func encounterCard(_ encounter: EncounterTimelineEntry, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    if !encounter.eventName.isEmpty {
                        Text(encounter.eventName)
                            .font(.subheadline.weight(.semibold))
                    } else {
                        Text("Encounter")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    let meta = [
                        encounter.occurredAt.map { $0.formatted(date: .abbreviated, time: .omitted) },
                        encounter.locationName.isEmpty ? nil : encounter.locationName,
                    ]
                    .compactMap { $0 }
                    .joined(separator: " · ")

                    if !meta.isEmpty {
                        Text(meta)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }

            if !encounter.notes.isEmpty {
                Text(encounter.notes)
                    .font(.body)
                    .foregroundStyle(.primary)
            }
        }
        .padding(.vertical, 2)
        .accessibilityIdentifier("personDetailEncounterRow_\(index)")
    }

    // MARK: - Helpers

    private func initialsAvatar(name: String, size: CGFloat) -> some View {
        let initials = name
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map { String($0).uppercased() }
            .joined()
        return Text(initials.isEmpty ? "?" : initials)
            .font(.system(size: size * 0.38, weight: .semibold))
            .foregroundStyle(AppTheme.accent)
            .frame(width: size, height: size)
            .background(AppTheme.accent.opacity(0.12), in: Circle())
    }

    private func membershipBinding(for option: CircleMembershipOption) -> Binding<Bool> {
        Binding(
            get: {
                organizationViewModel?.personDetail(for: detail.contact.id)?.membershipOptions
                    .first(where: { $0.id == option.id })?.isMember ?? option.isMember
            },
            set: { _ in
                try? organizationViewModel?.toggleMembership(contactID: detail.contact.id, circleID: option.id)
            }
        )
    }

    @ViewBuilder
    private func detailRow(_ title: String, value: String, identifier: String? = nil) -> some View {
        if !value.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.body)
                    .accessibilityIdentifier(identifier ?? "")
            }
            .padding(.vertical, 2)
        }
    }
}
