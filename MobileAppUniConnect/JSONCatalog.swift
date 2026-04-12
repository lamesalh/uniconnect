// Loads societies and events from the JSON files shipped in the app bundle.
// If a file’s missing or broken, we fall back to hard-coded samples and show a gentle notice on Home.

import Foundation
import Observation

@Observable
@MainActor
final class JSONCatalog {
    private(set) var events: [EventItem] = []
    private(set) var societies: [SocietySummary] = []
    // Filled in when we had to use samples — handy so you’re not staring at a silent failure.
    private(set) var loadNotice: String?

    func reloadFromBundle() {
        loadNotice = nil
        var messages: [String] = []

        events = Self.decodeArray(
            resourceName: "events",
            as: EventItem.self,
            fallback: EventItem.sampleFeed,
            messages: &messages
        )
        societies = Self.decodeArray(
            resourceName: "societies",
            as: SocietySummary.self,
            fallback: SocietySummary.sampleList,
            messages: &messages
        )
        if !messages.isEmpty {
            loadNotice = messages.joined(separator: " ")
        }
    }

    private static func decodeArray<T: Decodable>(
        resourceName: String,
        as _: T.Type,
        fallback: [T],
        messages: inout [String]
    ) -> [T] {
        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "json") else {
            messages.append("Missing \(resourceName).json; using built-in samples.")
            return fallback
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            return try decoder.decode([T].self, from: data)
        } catch {
            messages.append("Could not read \(resourceName).json (\(error.localizedDescription)); using built-in samples.")
            return fallback
        }
    }
}
