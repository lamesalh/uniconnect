
import SwiftUI

struct CreateAccountView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?
    @State private var isBusy = false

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
                    if isBusy {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Create account")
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
        Task { @MainActor in
            let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, trimmed.contains("@") else {
                errorMessage = AuthError.invalidEmail.localizedDescription
                return
            }
            guard password.count >= 8 else {
                errorMessage = AuthError.passwordTooShort(minimum: 8).localizedDescription
                return
            }
            guard password == confirmPassword else {
                errorMessage = AuthError.passwordsDoNotMatch.localizedDescription
                return
            }
            isBusy = true
            errorMessage = nil
            let result = AuthenticationCoordinator.register(
                email: trimmed,
                password: password,
                confirmPassword: confirmPassword
            )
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

#Preview {
    NavigationStack {
        CreateAccountView()
            .environment(AppState())
    }
}
