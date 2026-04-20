// Starts the app. Keeps RSVPs, joins, and profile on this phone.

import SwiftData
import SwiftUI
#if canImport(FirebaseCore)
import FirebaseCore
#endif

@main
struct MobileAppUniConnectApp: App {
    init() {
#if canImport(FirebaseCore)
        FirebaseApp.configure()
#endif
    }

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            EventRSVPRecord.self,
            SocietyMembershipRecord.self,
            UserProfileRecord.self,
        ])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not open SwiftData store: \(error.localizedDescription)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
