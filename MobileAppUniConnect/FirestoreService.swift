import Combine
import Foundation
import FirebaseFirestore

class FirestoreService: ObservableObject {
    @Published var items: [Item] = []
    @Published var events: [EventItem] = []
    @Published var societies: [SocietySummary] = []
    @Published var loadNotice: String?
    private let db = Firestore.firestore()
    private var hasAttemptedSeed = false

    func fetchItems() {
        db.collection("items").getDocuments { snapshot, error in
            if let error = error {
                print("Error getting documents: \(error.localizedDescription)")
                return
            }
            guard let documents = snapshot?.documents else {
                print("No documents found in 'items' collection.")
                return
            }
            self.items = documents.map { docSnapshot -> Item in
                let data = docSnapshot.data()
                let name = data["name"] as? String ?? "Unnamed"
                let description = data["description"] as? String ?? "No description"
                return Item(id: docSnapshot.documentID, name: name, description: description)
            }
            print("Fetched items: \(self.items)")
        }
    }

    func reloadCatalog() {
        loadNotice = "Loading campus catalog..."
        let group = DispatchGroup()

        var loadedEvents: [EventItem] = []
        var loadedSocieties: [SocietySummary] = []
        var firstErrorMessage: String?

        group.enter()
        fetchEvents { result in
            switch result {
            case .success(let values):
                loadedEvents = values
            case .failure(let error):
                if firstErrorMessage == nil {
                    firstErrorMessage = error.localizedDescription
                }
            }
            group.leave()
        }

        group.enter()
        fetchSocieties { result in
            switch result {
            case .success(let values):
                loadedSocieties = values
            case .failure(let error):
                if firstErrorMessage == nil {
                    firstErrorMessage = error.localizedDescription
                }
            }
            group.leave()
        }

        group.notify(queue: .main) {
            self.events = loadedEvents
            self.societies = self.mergeSocietiesWithEventCounts(base: loadedSocieties, events: loadedEvents)
            self.loadNotice = firstErrorMessage
            if loadedEvents.isEmpty, loadedSocieties.isEmpty, firstErrorMessage == nil {
                self.seedCatalogIfNeeded()
            }
        }

        fetchItems()
    }

    func society(for event: EventItem) -> SocietySummary? {
        guard
            let societyId = event.societyId,
            let uuid = UUID(uuidString: societyId)
        else {
            return nil
        }
        return societies.first(where: { $0.id == uuid })
    }

    private func mergeSocietiesWithEventCounts(base: [SocietySummary], events: [EventItem]) -> [SocietySummary] {
        let eventCountsBySociety = Dictionary(
            grouping: events.compactMap(\.societyId).compactMap(UUID.init(uuidString:)),
            by: { $0 }
        ).mapValues(\.count)

        return base.map { society in
            var copy = society
            copy.upcomingEvents = eventCountsBySociety[society.id] ?? 0
            return copy
        }
    }

    private func fetchEvents(completion: @escaping (Result<[EventItem], Error>) -> Void) {
        fetchFirstNonEmpty(from: ["events", "Events", "event"]) { result in
            switch result {
            case .success(let documents):
                completion(.success(documents.map { self.mapEvent(document: $0) }))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    private func fetchSocieties(completion: @escaping (Result<[SocietySummary], Error>) -> Void) {
        fetchFirstNonEmpty(from: ["societies", "Societies", "society"]) { result in
            switch result {
            case .success(let documents):
                completion(.success(documents.compactMap { self.mapSociety(document: $0) }))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    private func mapEvent(document: QueryDocumentSnapshot) -> EventItem {
        let data = document.data()

        let title = string(data, keys: ["title", "name"], fallback: "Untitled event")
        let societyId = optionalString(data, keys: ["societyId", "societyID", "society_id"]).map(normalizedUUIDString(from:))
        let societyName = string(data, keys: ["societyName"], fallback: "Unknown society")
        let dateSummary = string(data, keys: ["dateSummary", "date"], fallback: "Date coming soon")
        let calendarDate = optionalString(data, keys: ["calendarDate"])
        let locationSummary = string(data, keys: ["locationSummary", "location"], fallback: "Campus")
        let details = string(data, keys: ["details", "description"], fallback: "No details yet.")
        let category = string(data, keys: ["category"], fallback: "General")
        let attendeeLimit = int(data, keys: ["attendeeLimit"], fallback: 0)
        let currentAttendees = int(data, keys: ["currentAttendees"], fallback: 0)
        let latitude = double(data, keys: ["latitude"])
        let longitude = double(data, keys: ["longitude"])

        return EventItem(
            id: document.documentID,
            title: title,
            societyId: societyId,
            societyName: societyName,
            dateSummary: dateSummary,
            calendarDate: calendarDate,
            locationSummary: locationSummary,
            details: details,
            category: category,
            attendeeLimit: attendeeLimit,
            currentAttendees: currentAttendees,
            latitude: latitude,
            longitude: longitude
        )
    }

    private func mapSociety(document: QueryDocumentSnapshot) -> SocietySummary? {
        let data = document.data()
        let idString = string(data, keys: ["id"], fallback: document.documentID)
        guard let id = UUID(uuidString: normalizedUUIDString(from: idString)) else { return nil }

        return SocietySummary(
            id: id,
            name: string(data, keys: ["name"], fallback: "Unnamed society"),
            category: string(data, keys: ["category"], fallback: "General"),
            memberCount: int(data, keys: ["memberCount"], fallback: 0),
            shortDescription: string(data, keys: ["shortDescription", "description"], fallback: "No description yet."),
            upcomingEvents: int(data, keys: ["upcomingEvents"], fallback: 0)
        )
    }

    private func string(_ data: [String: Any], keys: [String], fallback: String) -> String {
        for key in keys {
            if let value = data[key] as? String, !value.isEmpty {
                return value
            }
        }
        return fallback
    }

    private func optionalString(_ data: [String: Any], keys: [String]) -> String? {
        for key in keys {
            if let value = data[key] as? String, !value.isEmpty {
                return value
            }
        }
        return nil
    }

    private func int(_ data: [String: Any], keys: [String], fallback: Int) -> Int {
        for key in keys {
            if let value = data[key] as? Int {
                return value
            }
            if let value = data[key] as? NSNumber {
                return value.intValue
            }
        }
        return fallback
    }

    private func double(_ data: [String: Any], keys: [String]) -> Double? {
        for key in keys {
            if let value = data[key] as? Double {
                return value
            }
            if let value = data[key] as? NSNumber {
                return value.doubleValue
            }
        }
        return nil
    }

    private func fetchFirstNonEmpty(from collections: [String], completion: @escaping (Result<[QueryDocumentSnapshot], Error>) -> Void) {
        fetchDocuments(in: collections, index: 0, completion: completion)
    }

    private func fetchDocuments(in collections: [String], index: Int, completion: @escaping (Result<[QueryDocumentSnapshot], Error>) -> Void) {
        guard index < collections.count else {
            completion(.success([]))
            return
        }

        db.collection(collections[index]).getDocuments { snapshot, error in
            if let error {
                completion(.failure(error))
                return
            }
            let docs = snapshot?.documents ?? []
            if docs.isEmpty {
                self.fetchDocuments(in: collections, index: index + 1, completion: completion)
            } else {
                completion(.success(docs))
            }
        }
    }

    private func normalizedUUIDString(from raw: String) -> String {
        if UUID(uuidString: raw) != nil {
            return raw
        }
        var bytes = [UInt8](repeating: 0, count: 16)
        for (index, value) in raw.utf8.enumerated() {
            bytes[index % 16] = bytes[index % 16] &+ value
        }
        let hex = bytes.map { String(format: "%02x", $0) }.joined()
        return "\(hex.prefix(8))-\(hex.dropFirst(8).prefix(4))-\(hex.dropFirst(12).prefix(4))-\(hex.dropFirst(16).prefix(4))-\(hex.dropFirst(20).prefix(12))"
    }

    private func seedCatalogIfNeeded() {
        guard !hasAttemptedSeed else {
            loadNotice = "No data found yet. Add event and society documents in Firestore."
            return
        }
        hasAttemptedSeed = true
        loadNotice = "No data yet, adding starter societies and events..."

        let group = DispatchGroup()

        for society in SocietySummary.sampleList {
            group.enter()
            let payload: [String: Any] = [
                "id": society.id.uuidString,
                "name": society.name,
                "category": society.category,
                "memberCount": society.memberCount,
                "shortDescription": society.shortDescription,
                "upcomingEvents": society.upcomingEvents
            ]
            db.collection("societies").document(society.id.uuidString).setData(payload, merge: true) { _ in
                group.leave()
            }
        }

        for event in EventItem.sampleFeed {
            group.enter()
            var payload: [String: Any] = [
                "title": event.title,
                "societyId": event.societyId ?? "",
                "societyName": event.societyName,
                "dateSummary": event.dateSummary,
                "calendarDate": event.calendarDate ?? "",
                "locationSummary": event.locationSummary,
                "details": event.details,
                "category": event.category,
                "attendeeLimit": event.attendeeLimit,
                "currentAttendees": event.currentAttendees
            ]
            if let latitude = event.latitude { payload["latitude"] = latitude }
            if let longitude = event.longitude { payload["longitude"] = longitude }
            db.collection("events").document(event.id).setData(payload, merge: true) { _ in
                group.leave()
            }
        }

        group.notify(queue: .main) {
            self.loadNotice = "Starter data added. Pull to refresh."
            self.reloadCatalog()
        }
    }
}
