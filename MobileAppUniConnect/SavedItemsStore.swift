// Keeps RSVP and society choices on this device using UserDefaults (same idea as saving scores in the labs).

import Foundation

enum SavedItemsStore {
    private static let rsvpKey = "savedRsvpEventIds"
    private static let joinedSocietiesKey = "savedJoinedSocietyIds"

    static func loadRsvpEventIds() -> Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: rsvpKey) ?? [])
    }

    static func saveRsvpEventIds(_ ids: Set<String>) {
        UserDefaults.standard.set(Array(ids), forKey: rsvpKey)
    }

    static func loadJoinedSocietyIds() -> Set<UUID> {
        let strings = UserDefaults.standard.stringArray(forKey: joinedSocietiesKey) ?? []
        return Set(strings.compactMap { UUID(uuidString: $0) })
    }

    static func saveJoinedSocietyIds(_ ids: Set<UUID>) {
        UserDefaults.standard.set(ids.map(\.uuidString), forKey: joinedSocietiesKey)
    }
}
