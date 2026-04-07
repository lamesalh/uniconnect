//
//  CreateAccountView.swift
//  MobileAppUniConnect
//
//  Created by lames on 06/04/2026.
//

import SwiftUI

struct CreateAccountView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.fieldSpacing) {
                Text("Create account")
                    .font(.title2.weight(.semibold))
                    .padding(.bottom, 4)

                accountField(title: "Email") {
                    TextField("name@university.ac.uk", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                accountField(title: "Choose password") {
                    SecureField("Password", text: $password)
                        .textContentType(.newPassword)
                }

                accountField(title: "Repeat password") {
                    SecureField("Repeat password", text: $confirmPassword)
                        .textContentType(.newPassword)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                Button(action: attemptCreateAccount) {
                    Text("Create account")
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 8)
            }
            .padding(Theme.cardPadding)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Back") {
                    dismiss()
                }
            }
        }
    }

    private func accountField<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            content()
                .formFieldChrome()
        }
    }

    private func attemptCreateAccount() {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.contains("@") else {
            errorMessage = "Enter a valid email address."
            return
        }
        guard password.count >= 8 else {
            errorMessage = "Password must be at least 8 characters."
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }
        errorMessage = nil
        appState.completeSignIn()
    }
}

#Preview {
    NavigationStack {
        CreateAccountView()
            .environment(AppState())
    }
}
