import SwiftUI

struct PeopleHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    @Bindable var entitlementStatusViewModel: EntitlementStatusViewModel

    @State private var searchQuery = ""
    @State private var scrubLetter: String? = nil

    // MARK: - Computed

    private var filteredContacts: [Contact] {
        let sorted = organizationViewModel.allContactsSortedByName
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return sorted }
        let lower = q.lowercased()
        return sorted.filter {
            $0.fullName.lowercased().contains(lower) ||
            $0.organizationName.lowercased().contains(lower)
        }
    }

    private var sections: [(letter: String, contacts: [Contact])] {
        var result: [(String, [Contact])] = []
        var current: (String, [Contact])? = nil
        for contact in filteredContacts {
            let sortKey = contact.familyName.isEmpty ? contact.fullName : contact.familyName
            let firstChar = sortKey.first.map { String($0).uppercased() } ?? "#"
            let letter = (firstChar.first?.isLetter == true) ? firstChar : "#"
            if current?.0 == letter {
                current!.1.append(contact)
            } else {
                if let c = current { result.append(c) }
                current = (letter, [contact])
            }
        }
        if let c = current { result.append(c) }
        return result
    }

    // MARK: - Body

    var body: some View {
        ScrollViewReader { proxy in
            ZStack(alignment: .trailing) {
                contactList
                if searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !sections.isEmpty {
                    scrubberView(proxy: proxy)
                }
            }
        }
        .navigationTitle("People")
        .task {
            try? organizationViewModel.refresh()
            try? viewModel.refreshState()
            await entitlementStatusViewModel.refresh()
        }
        .refreshable {
            try? viewModel.refreshState()
            try? organizationViewModel.refresh()
            await entitlementStatusViewModel.refresh()
        }
    }

    // MARK: - Contact list

    private var contactList: some View {
        List {
            if filteredContacts.isEmpty && !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                ContentUnavailableView.search(text: searchQuery)
            } else if filteredContacts.isEmpty {
                ContentUnavailableView(
                    "No People Yet",
                    systemImage: "person.crop.circle.badge.plus",
                    description: Text("Capture a contact to see them here.")
                )
            } else {
                ForEach(sections, id: \.letter) { section in
                    Section(section.letter) {
                        ForEach(section.contacts, id: \.id) { contact in
                            personRow(contact)
                        }
                    }
                    .id(section.letter)
                }
            }
        }
        .listStyle(.insetGrouped)
        .searchable(text: $searchQuery, prompt: "Search people")
    }

    // MARK: - Person row

    @ViewBuilder
    private func personRow(_ contact: Contact) -> some View {
        if let detail = organizationViewModel.personDetail(for: contact.id) {
            NavigationLink {
                PersonDetailView(detail: detail, organizationViewModel: organizationViewModel)
            } label: {
                personRowLabel(contact)
            }
            .accessibilityIdentifier("personRow_\(contact.fullName)")
        }
    }

    private func personRowLabel(_ contact: Contact) -> some View {
        HStack(spacing: 12) {
            initialsAvatar(name: contact.fullName, size: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(contact.fullName)
                    .font(.body)
                    .foregroundStyle(.primary)

                if !contact.organizationName.isEmpty {
                    Text(contact.organizationName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)

            if let date = contact.mostRecentEncounterAt {
                Text(relativeDate(date))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 2)
    }

    // MARK: - A-Z Scrubber

    private func scrubberView(proxy: ScrollViewProxy) -> some View {
        let letters = sections.map(\.letter)
        let itemH: CGFloat = 18
        let spacing: CGFloat = 2

        return VStack(spacing: spacing) {
            ForEach(letters, id: \.self) { letter in
                Text(letter)
                    .font(.system(size: 11, weight: .semibold))
                    .frame(width: 20, height: itemH)
                    .foregroundStyle(scrubLetter == letter ? .white : AppTheme.accent)
                    .background(
                        scrubLetter == letter ? AppTheme.accent : Color.clear,
                        in: Circle()
                    )
            }
        }
        .padding(.vertical, 4)
        .padding(.trailing, 4)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .local)
                .onChanged { value in
                    let step = itemH + spacing
                    let index = max(0, min(letters.count - 1, Int(value.location.y / step)))
                    let letter = letters[index]
                    if scrubLetter != letter {
                        scrubLetter = letter
                        withAnimation(.easeOut(duration: 0.08)) {
                            proxy.scrollTo(letter, anchor: .top)
                        }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }
                .onEnded { _ in scrubLetter = nil }
        )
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

    private func relativeDate(_ date: Date) -> String {
        let days = Calendar.current.dateComponents([.day], from: date, to: .now).day ?? 0
        switch days {
        case 0: return "Today"
        case 1: return "1d"
        default: return "\(days)d"
        }
    }
}
