// Turns a password into a fixed-size digest. We mix in the email as a simple salt so identical
// passwords for two accounts don’t produce identical hashes.

import CryptoKit
import Foundation

enum PasswordHasher {
    static func digest(password: String, normalizedEmail: String) -> Data {
        let salt = normalizedEmail.lowercased()
        let material = Data((password + "|" + salt).utf8)
        return Data(SHA256.hash(data: material))
    }
}
