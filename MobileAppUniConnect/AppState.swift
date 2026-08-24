import Observation
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

@Observable
final class AppState {
    private(set) var isAuthenticated = false
    private(set) var sessionUserId: String?
    private(set) var displayEmail: String?

    init() {
#if canImport(FirebaseAuth)
        if let user = Auth.auth().currentUser {
            isAuthenticated = true
            sessionUserId = user.uid
            displayEmail = user.email
    
        }
#endif
    }

    func completeSignIn(sessionUserId: String, displayEmail: String?) {
        self.sessionUserId = sessionUserId
        self.displayEmail = displayEmail
        isAuthenticated = true
    }

    func signOut() {
#if canImport(FirebaseAuth)
        try? Auth.auth().signOut()
#endif
        sessionUserId = nil
        displayEmail = nil
        isAuthenticated = false
    }
}