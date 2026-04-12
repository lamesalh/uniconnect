// Picks the main tab view after sign-in, otherwise shows the welcome stack (NavigationStack like Lab 3).

import SwiftUI

struct ContentView: View {
    @State private var appState = AppState()

    var body: some View {
        Group {
            if appState.isAuthenticated {
                MainTabView()
            } else {
                NavigationStack {
                    WelcomeView()
                }
            }
        }
        .environment(appState)
    }
}

#Preview {
    ContentView()
}
