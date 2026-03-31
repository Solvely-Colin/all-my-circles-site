import SwiftUI

struct PersonDetailView: View {
    let detail: PersonDetailSnapshot
    var organizationViewModel: PeopleOrganizationViewModel?

    @State private var showingLogEncounter = false

    var body: some View {
        List {
            Section("Contact") {
                detailRow("Full name", value: detail.contact.fullName, identifier: "personDetailName")
                detailRow("Organization", value: detail.contact.organizationName)
                detailRow("Role", value: detail.contact.roleTitle)
                detailRow("Email", value: detail.contact.emailAddress)
                detailRow("Phone", value: detail.contact.phoneNumber)
                detailRow("LinkedIn", value: detail.contact.linkedInURL)
                detailRow("Notes", value: detail.contact.notes)
            }
            .accessibilityIdentifier("personDetailIdentityHeroCard")

            Section("Circle Memberships") {
                if detail.circleNames.isEmpty && (organizationViewModel == nil || detail.membershipOptions.isEmpty) {
                    Text("Not in any circles")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("personDetailCircleMembershipsValue")
                } else {
                    if !detail.circleNames.isEmpty {
                        Text(detail.circleNames.joined(separator: ", "))
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("personDetailCircleMembershipsValue")
                    }
                    if let organizationViewModel, !detail.membershipOptions.isEmpty {
                        ForEach(detail.membershipOptions) { option in
                            Toggle(isOn: membershipBinding(for: option)) {
                                Text([option.emoji, option.name].filter { !$0.isEmpty }.joined(separator: " "))
                            }
                            .accessibilityIdentifier("personDetailMembershipToggle_\(option.name.replacingOccurrences(of: " ", with: "-").lowercased())")
                        }
                    }
                }
            }

            Section {
                if detail.encounterTimeline.isEmpty {
                    Text("No encounters recorded yet")
                        .foregroundStyle(.secondary)
                } else {
                    if let firstEventName = detail.encounterTimeline.first?.eventName, !firstEventName.isEmpty {
                        Text(firstEventName)
                            .font(.caption2)
                            .foregroundStyle(.clear)
                            .accessibilityIdentifier("personDetailEvent")
                            .accessibilityHidden(true)
                    }
                    ForEach(Array(detail.encounterTimeline.enumerated()), id: \.element.id) { index, encounter in
                        VStack(alignment: .leading, spacing: 4) {
                            if !encounter.eventName.isEmpty {
                                Text(encounter.eventName)
                                    .font(.subheadline.weight(.semibold))
                            }
                            let supporting = [encounter.locationName, encounter.occurredAt.map { $0.formatted(date: .abbreviated, time: .omitted) }]
                                .compactMap { $0 }
                                .filter { !$0.isEmpty }
                                .joined(separator: " • ")
                            if !supporting.isEmpty {
                                Text(supporting)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            if !encounter.notes.isEmpty {
                                Text(encounter.notes)
                                    .font(.body)
                            }
                            if let linkedEventName = encounter.linkedEventName, !linkedEventName.isEmpty {
                                detailRow("Linked event", value: linkedEventName, identifier: "personDetailLinkedEvent_\(index)")
                            }
                            if encounter.sourceLabels.isEmpty == false {
                                detailRow(
                                    encounter.sourceLabels.count > 1 ? "Sources" : "Source",
                                    value: encounter.sourceLabels.joined(separator: " • "),
                                    identifier: "personDetailSource_\(index)"
                                )
                            } else if let sourceLabel = encounter.sourceLabel, !sourceLabel.isEmpty {
                                detailRow("Source", value: sourceLabel, identifier: "personDetailSource_\(index)")
                            }
                        }
                        .padding(.vertical, 2)
                        .accessibilityIdentifier("personDetailEncounterRow_\(index)")
                    }
                }
            } header: {
                Text("Encounter History")
                    .accessibilityIdentifier("personDetailEncounterHistorySection")
            }

            if let mergeOutcomeSummary = detail.mergeOutcomeSummary {
                Section(mergeOutcomeSummary.title) {
                    detailRow("Outcome", value: mergeOutcomeSummary.outcomeLabel, identifier: "personDetailMergeOutcome")
                    detailRow("Details", value: mergeOutcomeSummary.message, identifier: "personDetailMergeMessage")
                }
            }

            if detail.sourceCaptureSummaries.isEmpty == false {
                Section("Source captures") {
                    ForEach(Array(detail.sourceCaptureSummaries.enumerated()), id: \.element.id) { index, sourceCapture in
                        VStack(alignment: .leading, spacing: 4) {
                            detailRow("Kind", value: sourceCapture.label, identifier: "personDetailSourceKind_\(index)")
                            detailRow("Original file", value: sourceCapture.originalFilename, identifier: "personDetailSourceFile_\(index)")
                            if let confidenceSummary = sourceCapture.confidenceSummary {
                                detailRow("Trust", value: confidenceSummary, identifier: "personDetailSourceConfidence_\(index)")
                            }
                            if let diagnosticsSummary = sourceCapture.diagnosticsSummary {
                                detailRow("Diagnostics", value: diagnosticsSummary, identifier: "personDetailSourceDiagnostics_\(index)")
                            }
                        }
                        .padding(.vertical, 2)
                        .accessibilityIdentifier("personDetailSourceCaptureRow_\(index)")
                    }
                }
            }
        }
        .navigationTitle(detail.contact.fullName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let organizationViewModel {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingLogEncounter = true
                    } label: {
                        Label("Log Encounter", systemImage: "plus.circle")
                    }
                    .accessibilityIdentifier("personDetailLogEncounterButton")
                }
            }
        }
        .sheet(isPresented: $showingLogEncounter) {
            if let organizationViewModel {
                EncounterCreateView(
                    contactName: detail.contact.fullName,
                    contactID: detail.contact.id,
                    organizationViewModel: organizationViewModel,
                    onDismiss: { showingLogEncounter = false }
                )
            }
        }
        .accessibilityIdentifier("personDetailView")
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
