// Friendly errors for the auth forms — everything maps to a sentence people can actually read.

import Foundation

enum AuthError: LocalizedError, Equatable {
    case invalidEmail
    case passwordTooShort(minimum: Int)
    case passwordsDoNotMatch
    case noAccountForEmail
    case invalidCredentials
    case emailAlreadyRegistered
    case keychainFailure(OSStatus)

    var errorDescription: String? {
        switch self {
        case .invalidEmail:
            return "Enter a valid university email address."
        case .passwordTooShort(let minimum):
            return "Password must be at least \(minimum) characters."
        case .passwordsDoNotMatch:
            return "Passwords do not match."
        case .noAccountForEmail:
            return "No account found for this email. Create an account first."
        case .invalidCredentials:
            return "Incorrect email or password."
        case .emailAlreadyRegistered:
            return "This email is already registered."
        case .keychainFailure:
            return "Could not save credentials securely. Try again or restart the app."
        }
    }
}
