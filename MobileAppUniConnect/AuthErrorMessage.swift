import Foundation
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

enum AuthErrorMessage {
    static func from(_ error: Error) -> String {
#if canImport(FirebaseAuth)
        let nsError = error as NSError
        if nsError.domain == AuthErrorDomain, let code = AuthErrorCode(rawValue: nsError.code) {
            switch code {
            case .operationNotAllowed:
                return "Email and password sign in is off in Firebase. Please enable it in Authentication settings."
            case .invalidEmail:
                return "This email format does not look right."
            case .emailAlreadyInUse:
                return "This email already has an account. Try sign in."
            case .wrongPassword:
                return "Password is not correct."
            case .userNotFound:
                return "No account found for this email."
            case .networkError:
                return "Network issue. Please check internet and try again."
            case .tooManyRequests:
                return "Too many tries right now. Please wait and try again."
            case .internalError:
                return "Firebase internal error (code \(nsError.code)). Check Auth setup and API key settings."
            default:
                return "\(code.localizedDescription) (code \(nsError.code))"
            }
        }
        return "\(nsError.localizedDescription) (domain: \(nsError.domain), code: \(nsError.code))"
#else
        return error.localizedDescription
#endif
    }
}
