import SwiftUI

struct CaptureHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let launchConfiguration: AppLaunchConfiguration

    @State private var showingWizard = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            contentView
            addButton
        }
        .navigationTitle("Capture")
        .navigationBarTitleDisplayMode(.large)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
        .sheet(isPresented: $showingWizard, onDismiss: {
            try? viewModel.refreshState()
        }) {
            CaptureWizardView(
                viewModel: viewModel,
                launchConfiguration: launchConfiguration,
                isPresented: $showingWizard
            )
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var contentView: some View {
        if viewModel.savedContacts.isEmpty && viewModel.currentDraft == nil {
            emptyState
        } else {
            contactTimeline
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "person.badge.plus")
                .font(.system(size: 48))
                .foregroundStyle(BentoTheme.tertiaryText)

            VStack(spacing: 6) {
                Text("No contacts yet")
                    .font(.headline)
                    .foregroundStyle(BentoTheme.primaryText)
                Text("Tap + to scan a card or add someone manually")
                    .font(.subheadline)
                    .foregroundStyle(BentoTheme.secondaryText)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }

    private var contactTimeline: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                // In-flight draft, if any
                if let draft = viewModel.currentDraft {
                    draftBanner(draft)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 8)
                }

                // Recent contacts
                if !viewModel.savedContacts.isEmpty {
                    Text("Recent")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(BentoTheme.tertiaryText)
                        .textCase(.uppercase)
                        .tracking(0.8)
                        .padding(.horizontal, 20)
                        .padding(.top, viewModel.currentDraft == nil ? 20 : 12)
                        .padding(.bottom, 6)

                    ForEach(viewModel.savedContacts) { contact in
                        contactRow(contact)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 5)
                    }
                }
            }
            .padding(.bottom, 100) // room for FAB
        }
    }

    private func draftBanner(_ draft: ContactDraft) -> some View {
        NavigationLink {
            DraftReviewView(viewModel: viewModel)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                    .foregroundStyle(BentoTheme.toneColor(.warm))
                    .frame(width: 20)

                VStack(alignment: .leading, spacing: 2) {
                    Text(draft.trimmedFullName.isEmpty ? "Untitled draft" : draft.trimmedFullName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(BentoTheme.primaryText)
                    Text("Draft in progress — tap to review")
                        .font(.caption)
                        .foregroundStyle(BentoTheme.secondaryText)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(BentoTheme.tertiaryText)
            }
            .padding(14)
            .background(BentoTheme.toneFill(.warm), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(BentoTheme.toneStroke(.warm), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("captureHomeDraftBanner")
    }

    private func contactRow(_ contact: Contact) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(BentoTheme.accentSoft)
                    .frame(width: 40, height: 40)
                Text(contact.displayInitials)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.accent)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(contact.displayName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(BentoTheme.primaryText)
                if !contact.organizationName.isEmpty {
                    Text(contact.organizationName)
                        .font(.caption)
                        .foregroundStyle(BentoTheme.secondaryText)
                }
            }

            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 14)
        .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(BentoTheme.border, lineWidth: 0.5)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(contact.displayName), \(contact.organizationName)")
    }

    // MARK: - FAB

    private var addButton: some View {
        Button {
            showingWizard = true
        } label: {
            Image(systemName: "plus")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(BentoTheme.accent, in: Circle())
                .shadow(color: BentoTheme.accent.opacity(0.35), radius: 14, x: 0, y: 8)
        }
        .padding(.trailing, 24)
        .padding(.bottom, 32)
        .accessibilityLabel("Add contact")
        .accessibilityIdentifier("captureAddFAB")
    }
}

// MARK: - Contact display helpers

private extension Contact {
    var displayName: String {
        if !fullName.trimmingCharacters(in: .whitespaces).isEmpty { return fullName }
        let parts = [givenName, familyName].filter { !$0.isEmpty }
        if !parts.isEmpty { return parts.joined(separator: " ") }
        return organizationName.isEmpty ? "Unknown" : organizationName
    }

    var displayInitials: String {
        let name = displayName
        let words = name.split(separator: " ").prefix(2)
        return words.compactMap { $0.first.map(String.init) }.joined().uppercased()
    }
}
