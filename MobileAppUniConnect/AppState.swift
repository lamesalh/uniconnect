//
//  AppState.swift
//  MobileAppUniConnect
//
//  Created by lames on 06/04/2026.
//

import Observation

/// Central application state for authentication flow. Replace with Firebase session when integrated.
@Observable
final class AppState {
    private(set) var isAuthenticated = false

    func completeSignIn() {
        isAuthenticated = true
    }

    func signOut() {
        isAuthenticated = false
    }
}
