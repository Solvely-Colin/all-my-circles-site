import SwiftUI

struct CircleCreateEditView: View {
    enum Mode {
        case create
        case edit(CircleSummary)
    }

    let mode: Mode
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    var onDismiss: () -> Void

    @State private var name: String
    @State private var emoji: String
    @State private var notes: String

    init(mode: Mode, organizationViewModel: PeopleOrganizationViewModel, onDismiss: @escaping () -> Void) {
        self.mode = mode
        self.organizationViewModel = organizationViewModel
        self.onDismiss = onDismiss
        switch mode {
        case .create:
            _name = State(initialValue: "")
            _emoji = State(initialValue: "")
            _notes = State(initialValue: "")
        case .edit(let circle):
            _name = State(initialValue: circle.name)
            _emoji = State(initialValue: circle.emoji)
            _notes = State(initialValue: circle.notes)
        }
    }

    private var isCreate: Bool {
        if case .create = mode { return true }
        return false
    }

    private var isSaveDisabled: Bool {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Emoji (optional)", text: $emoji)
                        .font(.title2)
                        .onChange(of: emoji) { _, newValue in
                            if newValue.count > 1 {
                                emoji = String(newValue.suffix(1))
                            }
                        }
                        .accessibilityIdentifier("circleEmojiField")

                    TextField("Circle name", text: $name)
                        .accessibilityIdentifier("circleNameField")

                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .accessibilityIdentifier("circleNotesField")
                }

                Section {
                    Button {
                        saveCircle()
                    } label: {
                        Text(isCreate ? "Create Circle" : "Save Changes")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(isSaveDisabled)
                    .accessibilityIdentifier("circleSaveButton")
                }
            }
            .navigationTitle(isCreate ? "New Circle" : "Edit Circle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onDismiss() }
                        .accessibilityIdentifier("circleCancelButton")
                }
            }
        }
    }

    private func saveCircle() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        switch mode {
        case .create:
            try? organizationViewModel.createCircle(name: trimmedName, emoji: emoji, notes: notes)
        case .edit(let circle):
            try? organizationViewModel.updateCircle(id: circle.id, name: trimmedName, emoji: emoji, notes: notes)
        }
        onDismiss()
    }
}
