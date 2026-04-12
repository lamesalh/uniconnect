// Account tab: @AppStorage for welcome toggles and profile text (simple persistence, no database).

import SwiftUI

struct AccountView: View {
    @Environment(AppState.self) private var appState
    @AppStorage("welcomeWantsReminders") private var welcomeWantsReminders = false
    @AppStorage("welcomeWantsSocietyAlerts") private var welcomeWantsSocietyAlerts = true
    @State private var notificationsEnabled = true
    @State private var reminderEnabled = true
    @State private var selectedInterests: Set<String> = ["Academic", "Sport"]

    private let allInterests = ["Academic", "Sport", "Arts", "Careers", "Campus", "Volunteering"]

    var body: some View {
        List {
            Section {
                HStack(spacing: 16) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(appState.displayEmail ?? "Student account")
                            .font(.headline)
                        Text("Signed in on this device")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
            }

            Section("From welcome") {
                Toggle("Event reminders preference", isOn: $welcomeWantsReminders)
                Toggle("Society highlights preference", isOn: $welcomeWantsSocietyAlerts)
            }

            Section("Preferences") {
                NavigationLink("Notifications") {
                    notificationSettingsView
                }
                NavigationLink("Interests") {
                    interestsView
                }
                NavigationLink("Edit profile") {
                    ProfileEditorView()
                }
            }

            Section {
                Button("Sign out", role: .destructive) {
                    appState.signOut()
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Account")
    }

    private var notificationSettingsView: some View {
        List {
            Section("General") {
                Toggle("Enable notifications", isOn: $notificationsEnabled)
                Toggle("Event reminders", isOn: $reminderEnabled)
            }
            Section("Delivery") {
                Text("Push notifications")
                Text("In-app alerts")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var interestsView: some View {
        List {
            Section("Select your interests") {
                ForEach(allInterests, id: \.self) { interest in
                    Button {
                        toggleInterest(interest)
                    } label: {
                        HStack {
                            Text(interest)
                            Spacer()
                            if selectedInterests.contains(interest) {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Theme.accent)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Interests")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggleInterest(_ interest: String) {
        if selectedInterests.contains(interest) {
            selectedInterests.remove(interest)
        } else {
            selectedInterests.insert(interest)
        }
    }
}

private struct ProfileEditorView: View {
    @AppStorage("profileFullName") private var fullName = ""
    @AppStorage("profileCourse") private var course = ""
    @AppStorage("profileYear") private var year = ""
    @AppStorage("profileBio") private var bio = ""

    var body: some View {
        List {
            Section("Profile") {
                TextField("Full name", text: $fullName, prompt: Text("Your name"))
                TextField("Course", text: $course, prompt: Text("e.g. Computer Science"))
                TextField("Study year", text: $year, prompt: Text("e.g. Year 2"))
            }

            Section("Bio") {
                TextField("About you", text: $bio, axis: .vertical)
                    .lineLimit(3...5)
            }

            Section {
                Text("Stored with @AppStorage on this device (same idea as the welcome toggles).")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        AccountView()
            .environment(AppState())
    }
}
