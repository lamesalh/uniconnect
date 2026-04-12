// Email + password sign-in; checks are duplicated lightly here for instant feedback before hitting the backend enum.

import SwiftUI

struct SignInView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isBusy = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.fieldSpacing) {
                Text("Sign in")
                    .font(.title2.weight(.semibold))
                    .padding(.bottom, 4)

                LabeledField(title: "Email") {
                    TextField("name@university.ac.uk", text: $email)
                        .textContentType(.username)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                LabeledField(title: "Password") {
                    SecureField("Password", text: $password)
                        .textContentType(.password)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                Button(action: attemptSignIn) {
                    if isBusy {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Sign in")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isBusy)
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
                .disabled(isBusy)
            }
        }
    }

    private func attemptSignIn() {
        Task { @MainActor in
            let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, trimmed.contains("@") else {
                errorMessage = AuthError.invalidEmail.localizedDescription
                return
            }
            guard password.count >= 6 else {
                errorMessage = AuthError.passwordTooShort(minimum: 6).localizedDescription
                return
            }
            isBusy = true
            errorMessage = nil
            let result = AuthenticationCoordinator.signIn(email: trimmed, password: password)
            isBusy = false
            switch result {
            case .success(let uid):
                appState.completeSignIn(sessionUserId: uid, displayEmail: trimmed)
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
    }
}

private struct LabeledField<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            content()
                .formFieldChrome()
        }
    }
}

#Preview {
    NavigationStack {
        SignInView()
            .environment(AppState())
    }
}
