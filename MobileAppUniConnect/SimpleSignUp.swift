// Shared authentication validation errors used by sign in and registration views.

import Foundation

enum AuthError: LocalizedError, Equatable {
    case invalidEmail
    case passwordTooShort(minimum: Int)
    case passwordsDoNotMatch
    case noAccountForEmail
    case invalidCredentials
    case emailAlreadyRegistered

    var errorDescription: String? {
        switch self {
        case .invalidEmail: "Enter a valid university email address."
        case .passwordTooShort(let minimum): "Password must be at least \(minimum) characters."
        case .passwordsDoNotMatch: "Passwords do not match."
        case .noAccountForEmail: "No account found for this email. Create an account first."
        case .invalidCredentials: "Incorrect email or password."
        case .emailAlreadyRegistered: "This email is already registered."
        }
    }
}
