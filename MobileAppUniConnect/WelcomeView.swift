import SwiftUI

struct WelcomeView: View {
    private let tips: [WelcomeTip] = [
        WelcomeTip(
            symbol: "person.3.sequence",
            title: "Societies in one feed",
            detail: "Search by interest, see member counts, and save societies you care about."
        ),
        WelcomeTip(
            symbol: "calendar.badge.clock",
            title: "Plan around real dates",
            detail: "Filter events by category and RSVP so your week stays organised."
        ),
        WelcomeTip(
            symbol: "lock.shield",
            title: "Privacy-minded sign-in",
            detail: "Password digests live in the Keychain; society and event listings load from JSON in the app bundle, as in typical native Swift lab work."
        ),
    ]

    @State private var selectedTip = 0
    @AppStorage("welcomeWantsReminders") private var wantsReminders = false
    @AppStorage("welcomeWantsSocietyAlerts") private var wantsSocietyAlerts = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Campus Societies")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)
                Text("Clubs, societies, and open events for a busy UK campus week.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, 20)

            TabView(selection: $selectedTip) {
                ForEach(Array(tips.enumerated()), id: \.offset) { index, tip in
                    WelcomeTipCard(tip: tip)
                        .padding(.vertical, 6)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .frame(height: 200)
            .padding(.bottom, 8)

            VStack(alignment: .leading, spacing: 14) {
                Text("Tailor your experience")
                    .font(.headline)
                Toggle("Show event reminders in Account", isOn: $wantsReminders)
                    .tint(Theme.accent)
                Toggle("Highlight society updates on Home", isOn: $wantsSocietyAlerts)
                    .tint(Theme.accent)
                Text("These choices are stored on this device only and help you explore the interface before you sign in.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.groupedSurface())
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            Spacer(minLength: 24)

            VStack(spacing: 12) {
                NavigationLink {
                    SignInView()
                } label: {
                    Text("Sign in")
                }
                .buttonStyle(PrimaryButtonStyle())

                NavigationLink {
                    CreateAccountView()
                } label: {
                    Text("Create account")
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
        .padding(Theme.cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

private struct WelcomeTip: Hashable {
    let symbol: String
    let title: String
    let detail: String
}

private struct WelcomeTipCard: View {
    let tip: WelcomeTip

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: tip.symbol)
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(tip.title)
                .font(.headline)
            Text(tip.detail)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        WelcomeView()
    }
}
