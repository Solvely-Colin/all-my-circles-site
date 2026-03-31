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
            Form {
                Section {
                    Toggle("Include date", isOn: $includeDate)
                        .accessibilityIdentifier("encounterIncludeDateToggle")
                    if includeDate {
                        DatePicker(
                            "Date",
                            selection: $occurredAt,
                            in: ...Date.now,
                            displayedComponents: [.date]
                        )
                        .accessibilityIdentifier("encounterDatePicker")
                    }
                } header: {
                    Text("When")
                }

                Section("Context") {
                    TextField("Location (e.g. conference, office, coffee shop)", text: $locationName)
                        .accessibilityIdentifier("encounterLocationField")
                    TextField("Event or occasion name", text: $eventName)
                        .accessibilityIdentifier("encounterEventNameField")
                    TextField("Notes — what you discussed, shared interests, follow-up…", text: $notes, axis: .vertical)
                        .lineLimit(4...8)
                        .accessibilityIdentifier("encounterNotesField")
                }

                Section {
                    Button {
                        saveEncounter()
                    } label: {
                        Text("Log Encounter")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(isSaveDisabled)
                    .accessibilityIdentifier("encounterSaveButton")
                }
            }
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
