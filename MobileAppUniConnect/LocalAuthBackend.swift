import Foundation

enum LocalAuthBackend {
    private static let registrationFlagPrefix = "app.auth.registered."

    static func register(email: String, password: String, confirmPassword: String) -> Result<String, AuthError> {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty, normalized.contains("@") else {
            return .failure(.invalidEmail)
        }
        guard password.count >= 8 else {
            return .failure(.passwordTooShort(minimum: 8))
        }
        guard password == confirmPassword else {
            return .failure(.passwordsDoNotMatch)
        }
        let key = registrationFlagPrefix + normalized.lowercased()
        if UserDefaults.standard.bool(forKey: key) {
            return .failure(.emailAlreadyRegistered)
        }
        let digest = PasswordHasher.digest(password: password, normalizedEmail: normalized)
        do {
            try KeychainCredentialStore.saveDigest(digest, normalizedEmail: normalized.lowercased())
        } catch let err as AuthError {
            return .failure(err)
        } catch {
            return .failure(.keychainFailure(0))
        }
        UserDefaults.standard.set(true, forKey: key)
        return .success("local:\(normalized.lowercased())")
    }

    static func signIn(email: String, password: String) -> Result<String, AuthError> {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty, normalized.contains("@") else {
            return .failure(.invalidEmail)
        }
        guard password.count >= 6 else {
            return .failure(.passwordTooShort(minimum: 6))
        }
        let key = registrationFlagPrefix + normalized.lowercased()
        guard UserDefaults.standard.bool(forKey: key) else {
            return .failure(.noAccountForEmail)
        }
        guard let stored = KeychainCredentialStore.loadDigest(normalizedEmail: normalized.lowercased()) else {
            return .failure(.noAccountForEmail)
        }
        let candidate = PasswordHasher.digest(password: password, normalizedEmail: normalized)
        guard stored.count == candidate.count, stored == candidate else {
            return .failure(.invalidCredentials)
        }
        return .success("local:\(normalized.lowercased())")
    }
}
