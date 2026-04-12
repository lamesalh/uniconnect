
import Foundation

enum AuthenticationCoordinator {
    static func register(email: String, password: String, confirmPassword: String) -> Result<String, AuthError> {
        LocalAuthBackend.register(email: email, password: password, confirmPassword: confirmPassword)
    }

    static func signIn(email: String, password: String) -> Result<String, AuthError> {
        LocalAuthBackend.signIn(email: email, password: password)
    }

    static func signOutEverywhere() {
    }
}
