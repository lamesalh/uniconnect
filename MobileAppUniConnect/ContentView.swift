import SwiftUI

struct ContentView: View {
    @State private var appState = AppState()
    @StateObject private var deviceStore = DeviceStore()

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
        .environmentObject(deviceStore)
        .onAppear {
            deviceStore.bindSession(userId: appState.sessionUserId)
        }
        .onChange(of: appState.sessionUserId) { _, newUserId in
            deviceStore.bindSession(userId: newUserId)
        }
    }
}
