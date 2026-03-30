import SwiftUI

struct PersonDetailView: View {
    let detail: PersonDetailSnapshot
    var organizationViewModel: PeopleOrganizationViewModel?

    @State private var showingLogEncounter = false

    var body: some View {
        ZStack {
            BentoTheme.canvas.ignoresSafeArea()

            List {
                Section {
                BentoCard(tone: .accent, prominence: 22) {
                    BentoSectionHeader(
                        eyebrow: "Relationship memory",
                        title: detail.contact.fullName,
                        detail: "Identity stays paired with role, organization, and saved context so recall does not collapse into a flat contact card."
                    )
                    detailRow("Full name", value: detail.contact.fullName, identifier: "personDetailName")
                    detailRow("Organization", value: detail.contact.organizationName)
                    detailRow("Role", value: detail.contact.roleTitle)
                    detailRow("Email", value: detail.contact.emailAddress)
                    detailRow("Phone", value: detail.contact.phoneNumber)
                    detailRow("LinkedIn", value: detail.contact.linkedInURL)
                    detailRow("Notes", value: detail.contact.notes)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .accessibilityIdentifier("personDetailIdentityHeroCard")
            }

            Section("Circle Memberships") {
                BentoCard(tone: .support, prominence: 18) {
                    detailRow(
                        "Circles",
                        value: detail.circleNames.isEmpty ? "None" : detail.circleNames.joined(separator: ", "),
                        identifier: "personDetailCircleMembershipsValue"
                    )

                    if let organizationViewModel, !detail.membershipOptions.isEmpty {
                        ForEach(detail.membershipOptions) { option in
                            Toggle(isOn: membershipBinding(for: option)) {
                                Text([option.emoji, option.name].filter { !$0.isEmpty }.joined(separator: " "))
                            }
                            .accessibilityIdentifier("personDetailMembershipToggle_\(option.name.replacingOccurrences(of: " ", with: "-").lowercased())")
                        }
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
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
                        BentoCard(tone: .neutral, prominence: 16) {
                            if !encounter.eventName.isEmpty {
                                Text(encounter.eventName)
                                    .font(.headline)
                                    .foregroundStyle(BentoTheme.primaryText)
                            }
                            let supporting = [encounter.locationName, encounter.occurredAt.map { $0.formatted(date: .abbreviated, time: .omitted) }]
                                .compactMap { $0 }
                                .filter { !$0.isEmpty }
                                .joined(separator: " • ")
                            if !supporting.isEmpty {
                                Text(supporting)
                                    .font(.caption)
                                    .foregroundStyle(BentoTheme.secondaryText)
                            }
                            if !encounter.notes.isEmpty {
                                Text(encounter.notes)
                                    .font(.body)
                                    .foregroundStyle(BentoTheme.primaryText)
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
                        .accessibilityIdentifier("personDetailEncounterRow_\(index)")
                        .padding(.vertical, 4)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }
                }
            } header: {
                Text("Encounter History")
                    .accessibilityIdentifier("personDetailEncounterHistorySection")
            }

            if let mergeOutcomeSummary = detail.mergeOutcomeSummary {
                Section(mergeOutcomeSummary.title) {
                    BentoCard(tone: .warm, prominence: 18) {
                        detailRow("Outcome", value: mergeOutcomeSummary.outcomeLabel, identifier: "personDetailMergeOutcome")
                        detailRow("Details", value: mergeOutcomeSummary.message, identifier: "personDetailMergeMessage")
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }

            if detail.sourceCaptureSummaries.isEmpty == false {
                Section("Source captures") {
                    ForEach(Array(detail.sourceCaptureSummaries.enumerated()), id: \.element.id) { index, sourceCapture in
                        BentoCard(tone: .support, prominence: 16) {
                            detailRow("Kind", value: sourceCapture.label, identifier: "personDetailSourceKind_\(index)")
                            detailRow("Original file", value: sourceCapture.originalFilename, identifier: "personDetailSourceFile_\(index)")
                            if let confidenceSummary = sourceCapture.confidenceSummary {
                                detailRow("Trust", value: confidenceSummary, identifier: "personDetailSourceConfidence_\(index)")
                            }
                            if let diagnosticsSummary = sourceCapture.diagnosticsSummary {
                                detailRow("Diagnostics", value: diagnosticsSummary, identifier: "personDetailSourceDiagnostics_\(index)")
                            }
                        }
                        .accessibilityIdentifier("personDetailSourceCaptureRow_\(index)")
                        .padding(.vertical, 4)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }
                }
            }
            }
            .scrollContentBackground(.hidden)
            .background(Color.clear)
        }
        .background(BentoTheme.canvas)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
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
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(BentoTheme.secondaryText)
                Text(value)
                    .font(.body)
                    .accessibilityIdentifier(identifier ?? "")
            }
            .padding(.vertical, 2)
        }
    }
}
