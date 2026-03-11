import SwiftUI

struct PersonDetailView: View {
    let contact: Contact

    var body: some View {
        List {
            Section("Identity") {
                detailRow("Full name", value: contact.fullName, identifier: "personDetailName")
                detailRow("Organization", value: contact.organizationName)
                detailRow("Role", value: contact.roleTitle)
                detailRow("Email", value: contact.emailAddress)
                detailRow("Phone", value: contact.phoneNumber)
                detailRow("LinkedIn", value: contact.linkedInURL)
                detailRow("Notes", value: contact.notes)
            }

            if let encounter = contact.encounters.first {
                Section("Encounter") {
                    detailRow("Event", value: encounter.eventName, identifier: "personDetailEvent")
                    detailRow("Location", value: encounter.locationName, identifier: "personDetailLocation")
                    detailRow("Notes", value: encounter.notes, identifier: "personDetailEncounterNotes")
                    if let occurredAt = encounter.occurredAt {
                        detailRow("Met on", value: occurredAt.formatted(date: .abbreviated, time: .omitted))
                    }
                }
            }

            if let sourceCapture = contact.sourceCaptures.first {
                Section("Source capture") {
                    detailRow("Kind", value: sourceCapture.captureKind.rawValue)
                    detailRow("Original file", value: sourceCapture.originalFilename, identifier: "personDetailSourceFile")
                }
            }
        }
        .navigationTitle(contact.fullName)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func detailRow(_ title: String, value: String, identifier: String? = nil) -> some View {
        if !value.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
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
