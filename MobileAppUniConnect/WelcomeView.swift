import SwiftUI

struct WelcomeView: View {
    @AppStorage("welcomeWantsReminders") private var wantsReminders = false
    @AppStorage("welcomeWantsSocietyAlerts") private var wantsSocietyAlerts = true

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Spacer(minLength: 8)

            VStack(alignment: .leading, spacing: 8) {
                Text("UniConnect")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)
                Text("Societies and events in one place.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 14) {
                Toggle("Reminders on Home", isOn: $wantsReminders)
                    .tint(Theme.accent)
                Toggle("Society shortcuts on Home", isOn: $wantsSocietyAlerts)
                    .tint(Theme.accent)
            }
            .padding(.vertical, 4)

            Spacer(minLength: 20)

            VStack(spacing: 12) {
                NavigationLink { SignInView() } label: { Text("Sign in") }
                    .buttonStyle(PrimaryButtonStyle())
                NavigationLink { CreateAccountView() } label: { Text("Create an account") }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .padding(Theme.cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

#Preview {
    NavigationStack { WelcomeView() }
}
