import SwiftUI

struct AccountView: View {
    @Environment(AppState.self) private var appState
    @EnvironmentObject private var deviceStore: DeviceStore

    @AppStorage("welcomeWantsReminders") private var welcomeWantsReminders = false
    @AppStorage("welcomeWantsSocietyAlerts") private var welcomeWantsSocietyAlerts = true
    @AppStorage("accountNotifEnabled") private var notificationsEnabled = true
    @AppStorage("accountNotifReminders") private var reminderEnabled = true
    @AppStorage("accountInterestPicks") private var interestsStorage = "Academic,Sport"

    private let allInterests = ["Academic", "Sport", "Arts", "Careers", "Campus", "Volunteering"]

    private var selectedInterests: Set<String> {
        Set(interestsStorage.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 16) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 4) {
                        if !deviceStore.profileFullName.isEmpty {
                            Text(deviceStore.profileFullName)
                                .font(.title3.weight(.semibold))
                            Text(appState.displayEmail ?? "Your account")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            Text(appState.displayEmail ?? "Your account")
                                .font(.headline)
                        }
                        Text("Signed in on this device.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
            }

            Section("From the welcome screen") {
                Toggle("Reminders on Home", isOn: $welcomeWantsReminders)
                Toggle("Society shortcuts on Home", isOn: $welcomeWantsSocietyAlerts)
            }

            Section("More settings") {
                NavigationLink("Notifications") {
                    notificationSettingsView
                }
                NavigationLink("Interests") {
                    interestsView
                }
                NavigationLink("Profile") {
                    ProfileEditorView()
                }
            }

            Section {
                Button("Sign out", role: .destructive) {
                    appState.signOut()
                }
            } footer: {
                Text("Sign out clears the Firebase session; your profile, joins, and RSVPs stay in Firestore.")
                    .font(.caption)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("You")
    }

    private var notificationSettingsView: some View {
        List {
            Section("Toggles") {
                Toggle("Enable notifications", isOn: $notificationsEnabled)
                Toggle("Event reminders", isOn: $reminderEnabled)
            }
            Section {
                Text("Just for show here — real push alerts need more setup from Apple.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var interestsView: some View {
        List {
            Section("Tap to pick a few") {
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
            Section {
                Text("Your picks are saved on this phone.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Interests")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggleInterest(_ interest: String) {
        var next = selectedInterests
        if next.contains(interest) {
            next.remove(interest)
        } else {
            next.insert(interest)
        }
        interestsStorage = next.sorted().joined(separator: ",")
    }
}

private struct ProfileEditorView: View {
    @EnvironmentObject private var deviceStore: DeviceStore

    @State private var fullName = ""
    @State private var course = ""
    @State private var year = ""
    @State private var bio = ""

    var body: some View {
        List {
            Section("About you") {
                TextField("Name", text: $fullName, prompt: Text("What should we call you?"))
                TextField("Course", text: $course, prompt: Text("e.g. Computer Science"))
                TextField("Year", text: $year, prompt: Text("e.g. Year 2"))
            }

            Section("Bio") {
                TextField("A line or two", text: $bio, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section {
                Text("Save updates your profile in Firestore and syncs to this device.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            fullName = deviceStore.profileFullName
            course = deviceStore.profileCourse
            year = deviceStore.profileYearOfStudy
            bio = deviceStore.profileBio
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    deviceStore.saveProfile(fullName: fullName, course: course, yearOfStudy: year, bio: bio)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        AccountView()
            .environment(AppState())
            .environmentObject(DeviceStore())
    }
}
