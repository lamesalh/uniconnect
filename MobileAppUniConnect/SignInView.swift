import SwiftUI
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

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

                LabeledFormField(title: "Email") {
                    TextField("name@university.ac.uk", text: $email)
                        .textContentType(.username)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                LabeledFormField(title: "Password") {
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
#if canImport(FirebaseAuth)
            Auth.auth().signIn(withEmail: trimmed, password: password) { result, error in
                Task { @MainActor in
                    isBusy = false
                    if let error {
                        errorMessage = AuthErrorMessage.from(error)
                        return
                    }
                    guard let user = result?.user else {
                        errorMessage = "Sign in failed. Please try again."
                        return
                    }
                    appState.completeSignIn(sessionUserId: user.uid, displayEmail: user.email ?? trimmed)
                }
            }
#else
            isBusy = false
            errorMessage = "Firebase Auth is not linked yet. Add FirebaseAuth package first."
#endif
        }
    }
}

#Preview {
    NavigationStack {
        SignInView()
            .environment(AppState())
    }
}
