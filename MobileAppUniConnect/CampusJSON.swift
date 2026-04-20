// Loads event and society lists from Firestore.

import Foundation
import Observation
#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

@Observable
@MainActor
final class CampusJSON {
    private(set) var events: [EventItem] = []
    private(set) var societies: [SocietySummary] = []
    private(set) var loadNotice: String?

    func reloadFromFirestore() {
#if canImport(FirebaseFirestore)
        loadNotice = nil
        Task {
            do {
                async let fetchedSocieties = Self.fetchSocieties()
                async let fetchedEvents = Self.fetchEvents()
                let (nextSocieties, nextEvents) = try await (fetchedSocieties, fetchedEvents)
                societies = nextSocieties
                events = nextEvents
                syncSocietyEventCounts()
            } catch {
                loadSampleData(with: "Firestore fetch error: \(error.localizedDescription). Using sample data.")
            }
        }
#else
        loadSampleData(with: "Firebase Firestore not linked yet. Add Firebase packages and GoogleService-Info.plist.")
#endif
    }

    func society(for event: EventItem) -> SocietySummary? {
        guard let raw = event.societyId, let uuid = UUID(uuidString: raw) else { return nil }
        return societies.first { $0.id == uuid }
    }

    private func loadSampleData(with message: String) {
        events = EventItem.sampleFeed
        societies = SocietySummary.sampleList
        syncSocietyEventCounts()
        loadNotice = message
    }

    private func syncSocietyEventCounts() {
        var next = societies
        for i in next.indices {
            let sid = next[i].id.uuidString.lowercased()
            let count = events.filter { event in
                guard let raw = event.societyId?.lowercased() else { return false }
                return raw == sid
            }.count
            next[i].upcomingEvents = count
        }
        societies = next
    }
}

#if canImport(FirebaseFirestore)
private extension CampusJSON {
    static func fetchEvents() async throws -> [EventItem] {
        let snapshot = try await Firestore.firestore().collection("events").getDocuments()
        return snapshot.documents.map(mapEventDocument)
    }

    static func fetchSocieties() async throws -> [SocietySummary] {
        let snapshot = try await Firestore.firestore().collection("societies").getDocuments()
        return snapshot.documents.compactMap(mapSocietyDocument)
    }

    static func mapEventDocument(_ document: QueryDocumentSnapshot) -> EventItem {
        let data = document.data()
        return EventItem(
            id: stringField("id", in: data) ?? document.documentID,
            title: stringField("title", in: data) ?? "Untitled Event",
            societyId: stringField("societyId", in: data),
            societyName: stringField("societyName", in: data) ?? "Unknown Society",
            dateSummary: stringField("dateSummary", in: data) ?? "TBC",
            calendarDate: stringField("calendarDate", in: data),
            locationSummary: stringField("locationSummary", in: data) ?? "Location TBC",
            details: stringField("details", in: data) ?? "No details provided.",
            category: stringField("category", in: data) ?? "General",
            attendeeLimit: intField("attendeeLimit", in: data) ?? 0,
            currentAttendees: intField("currentAttendees", in: data) ?? 0,
            latitude: doubleField("latitude", in: data),
            longitude: doubleField("longitude", in: data)
        )
    }

    static func mapSocietyDocument(_ document: QueryDocumentSnapshot) -> SocietySummary? {
        let data = document.data()
        let rawId = stringField("id", in: data) ?? document.documentID
        guard let uuid = UUID(uuidString: rawId) else { return nil }
        return SocietySummary(
            id: uuid,
            name: stringField("name", in: data) ?? "Unnamed Society",
            category: stringField("category", in: data) ?? "General",
            memberCount: intField("memberCount", in: data) ?? 0,
            shortDescription: stringField("shortDescription", in: data) ?? "No description provided.",
            upcomingEvents: intField("upcomingEvents", in: data) ?? 0
        )
    }

    static func stringField(_ key: String, in data: [String: Any]) -> String? {
        data[key] as? String
    }

    static func intField(_ key: String, in data: [String: Any]) -> Int? {
        if let value = data[key] as? Int { return value }
        if let value = data[key] as? Int64 { return Int(value) }
        if let value = data[key] as? Double { return Int(value) }
        return nil
    }

    static func doubleField(_ key: String, in data: [String: Any]) -> Double? {
        if let value = data[key] as? Double { return value }
        if let value = data[key] as? Int { return Double(value) }
        return nil
    }
}
#endif
