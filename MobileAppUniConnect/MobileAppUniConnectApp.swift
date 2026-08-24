import SwiftUI
import FirebaseCore

@main
struct MobileAppUniConnectApp: App {
    init() {
        configureFirebaseSafely()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }

    private func configureFirebaseSafely() {
        guard FirebaseApp.app() == nil else { return }

        guard let plistPath = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") else {
            print("Firebase skipped: GoogleService-Info.plist is not in app bundle resources.")
            return
        }

        guard let options = FirebaseOptions(contentsOfFile: plistPath) else {
            print("Firebase skipped: GoogleService-Info.plist could not be parsed.")
            return
        }

        FirebaseApp.configure(options: options)
    }
}
