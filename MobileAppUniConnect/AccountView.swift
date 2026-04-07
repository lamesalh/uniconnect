//
//  AccountView.swift
//  MobileAppUniConnect
//
//  Created by lames on 06/04/2026.
//

import SwiftUI

struct AccountView: View {
    @Environment(AppState.self) private var appState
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
                        Text("Student account")
                            .font(.headline)
                        Text("Signed in")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
            }

            Section("Preferences") {
                NavigationLink("Notifications") {
                    notificationSettingsView
                }
                NavigationLink("Interests") {
                    interestsView
                }
                NavigationLink("Edit profile") {
                    profileEditorView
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

    private var profileEditorView: some View {
        ProfileEditorView()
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
    @State private var fullName = "Lamiss Abdelkader"
    @State private var course = "Computer Science"
    @State private var year = "Year 3"
    @State private var bio = "Interested in societies, events, and collaborative learning."

    var body: some View {
        List {
            Section("Profile") {
                TextField("Full name", text: $fullName)
                TextField("Course", text: $course)
                TextField("Study year", text: $year)
            }

            Section("Bio") {
                TextField("About you", text: $bio, axis: .vertical)
                    .lineLimit(3...5)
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
