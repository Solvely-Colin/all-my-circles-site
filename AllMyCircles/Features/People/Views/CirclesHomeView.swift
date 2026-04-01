import SwiftUI

struct CirclesHomeView: View {
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    @State private var showingCreateSheet = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        ScrollView {
            if organizationViewModel.circleSummaries.isEmpty {
                ContentUnavailableView(
                    "No circles yet",
                    systemImage: "person.3.sequence",
                    description: Text("Tap + to create your first circle.")
                )
                .padding(.top, 60)
            } else {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(organizationViewModel.circleSummaries) { circle in
                        NavigationLink {
                            CircleDetailView(circleID: circle.id, organizationViewModel: organizationViewModel)
                        } label: {
                            CircleGridCell(circle: circle)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("circleCell_\(circle.name.replacingOccurrences(of: " ", with: "-").lowercased())")
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Circles")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingCreateSheet = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityIdentifier("createCircleButton")
            }
        }
        .sheet(isPresented: $showingCreateSheet) {
            CreateCircleSheet(organizationViewModel: organizationViewModel)
        }
        .task {
            try? organizationViewModel.seedSmartCirclesIfNeeded()
            try? organizationViewModel.refresh()
        }
        .refreshable {
            try? organizationViewModel.refresh()
        }
    }
}

struct CircleGridCell: View {
    let circle: CircleSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                ZStack {
                    Circle()
                        .fill(circleColor.opacity(0.15))
                        .frame(width: 44, height: 44)
                    if circle.emoji.isEmpty {
                        Image(systemName: "person.3.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(circleColor)
                    } else {
                        Text(circle.emoji)
                            .font(.system(size: 22))
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(circle.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text(memberCountLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !circle.smartRuleSeedSummary.isEmpty {
                Text(circle.smartRuleSeedSummary)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var memberCountLabel: String {
        circle.memberCount == 1 ? "1 member" : "\(circle.memberCount) members"
    }

    private var circleColor: Color {
        let colors: [Color] = [.blue, .purple, .pink, .orange, .green, .teal, .indigo, .cyan, .mint, .yellow]
        let index = abs(circle.id.hashValue) % colors.count
        return colors[index]
    }
}

struct CreateCircleSheet: View {
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var selectedEmoji = "⭕"

    private let emojiOptions = [
        "⭕", "🌟", "🎯", "💼", "🏠", "🎪", "🤖", "🤠", "🎓", "🏋️",
        "🌍", "💡", "🎨", "🏔️", "🚀", "🎵", "🍕", "📚", "🔬", "🤝",
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Circle name") {
                    TextField("e.g. SXSW 2026", text: $name)
                        .accessibilityIdentifier("createCircleNameField")
                }

                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(emojiOptions, id: \.self) { emoji in
                            Button {
                                selectedEmoji = emoji
                            } label: {
                                Text(emoji)
                                    .font(.title2)
                                    .frame(width: 48, height: 48)
                                    .background(
                                        selectedEmoji == emoji
                                            ? Color.accentColor.opacity(0.15)
                                            : Color(.tertiarySystemGroupedBackground),
                                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .stroke(selectedEmoji == emoji ? Color.accentColor.opacity(0.5) : Color.clear, lineWidth: 1.5)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("emojiOption_\(emoji)")
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("New Circle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        try? organizationViewModel.createCircle(name: name, emoji: selectedEmoji)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("confirmCreateCircleButton")
                }
            }
        }
    }
}
