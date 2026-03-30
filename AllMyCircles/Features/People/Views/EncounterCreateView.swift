import SwiftUI

struct EncounterCreateView: View {
    let contactName: String
    let contactID: UUID
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    var onDismiss: () -> Void

    @State private var occurredAt: Date = .now
    @State private var includeDate: Bool = true
    @State private var locationName: String = ""
    @State private var eventName: String = ""
    @State private var notes: String = ""

    private var isSaveDisabled: Bool {
        locationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && eventName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    BentoCard(tone: .accent, prominence: 22) {
                        BentoSectionHeader(
                            eyebrow: "Log Encounter",
                            title: contactName,
                            detail: "Record where you met, what you discussed, and any follow-up notes."
                        )
                    }
                    .padding(.horizontal, 16)

                    BentoCard(tone: .neutral, prominence: 20) {
                        VStack(alignment: .leading, spacing: 14) {
                            // When
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("When")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(BentoTheme.secondaryText)
                                    Spacer()
                                    Toggle("", isOn: $includeDate)
                                        .labelsHidden()
                                        .accessibilityIdentifier("encounterIncludeDateToggle")
                                }
                                if includeDate {
                                    DatePicker(
                                        "",
                                        selection: $occurredAt,
                                        in: ...Date.now,
                                        displayedComponents: [.date]
                                    )
                                    .labelsHidden()
                                    .datePickerStyle(.compact)
                                    .accessibilityIdentifier("encounterDatePicker")
                                }
                            }

                            // Where
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Where")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(BentoTheme.secondaryText)
                                TextField("Location (e.g. conference, office, coffee shop)", text: $locationName)
                                    .bentoFieldBackground(tone: .neutral)
                                    .accessibilityIdentifier("encounterLocationField")
                            }

                            // What event
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Event")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(BentoTheme.secondaryText)
                                TextField("Event or occasion name", text: $eventName)
                                    .bentoFieldBackground(tone: .neutral)
                                    .accessibilityIdentifier("encounterEventNameField")
                            }

                            // Notes / why
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Notes")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(BentoTheme.secondaryText)
                                TextField(
                                    "What you discussed, shared interests, follow-up actions…",
                                    text: $notes,
                                    axis: .vertical
                                )
                                .lineLimit(4...8)
                                .bentoFieldBackground(tone: .neutral)
                                .accessibilityIdentifier("encounterNotesField")
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    Button {
                        saveEncounter()
                    } label: {
                        Text("Log Encounter")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(BentoPrimaryButtonStyle())
                    .disabled(isSaveDisabled)
                    .padding(.horizontal, 16)
                    .accessibilityIdentifier("encounterSaveButton")
                }
                .padding(.vertical, 16)
            }
            .scrollContentBackground(.hidden)
            .background(BentoTheme.canvas)
            .bentoScreenBackground()
            .navigationTitle("Log Encounter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onDismiss() }
                        .accessibilityIdentifier("encounterCancelButton")
                }
            }
        }
    }

    private func saveEncounter() {
        try? organizationViewModel.logEncounter(
            contactID: contactID,
            occurredAt: includeDate ? occurredAt : nil,
            locationName: locationName,
            eventName: eventName,
            notes: notes
        )
        onDismiss()
    }
}
