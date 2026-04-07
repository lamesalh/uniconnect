//
//  ContentView.swift
//  MobileAppUniConnect
//
//  Created by lames on 06/04/2026.
//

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
