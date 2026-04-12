import Observation

@Observable
final class AppState {
    private(set) var isAuthenticated = false
    private(set) var sessionUserId: String?
    private(set) var displayEmail: String?

    func completeSignIn(sessionUserId: String, displayEmail: String?) {
        self.sessionUserId = sessionUserId
        self.displayEmail = displayEmail
        isAuthenticated = true
    }

    func signOut() {
        AuthenticationCoordinator.signOutEverywhere()
        sessionUserId = nil
        displayEmail = nil
        isAuthenticated = false
    }
}
