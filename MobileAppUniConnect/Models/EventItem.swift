import CoreLocation
import Foundation

struct EventItem: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let societyId: String?
    let societyName: String
    let dateSummary: String
    let calendarDate: String?
    let locationSummary: String
    let details: String
    let category: String
    let attendeeLimit: Int
    let currentAttendees: Int
    let latitude: Double?
    let longitude: Double?

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var plannerDay: Date? {
        guard let calendarDate, !calendarDate.isEmpty else { return nil }
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate]
        return f.date(from: calendarDate)
    }
}

extension EventItem {
    static let sampleFeed: [EventItem] = [
        EventItem(
            id: "evt-guild-fair",
            title: "Give It a Go fair",
            societyId: "550E8400-E29B-41D4-A716-446655440009",
            societyName: "Students' Guild",
            dateSummary: "Wed 24 Sep, 10:00",
            calendarDate: "2025-09-24",
            locationSummary: "Students' Union plaza",
            details: "Stalls from most societies in one place — grab a free tote, ask awkward questions, and find your people before lectures get serious.",
            category: "Campus",
            attendeeLimit: 400,
            currentAttendees: 260,
            latitude: 52.9538,
            longitude: -1.1542
        ),
        EventItem(
            id: "evt-stem-python",
            title: "Python basics for nervous beginners",
            societyId: "550E8400-E29B-41D4-A716-446655440002",
            societyName: "STEM Society",
            dateSummary: "Mon 29 Sep, 17:30",
            calendarDate: "2025-09-29",
            locationSummary: "STEM lab, Q building",
            details: "No experience needed — we’ll install everything together and build a tiny project you can actually show your coursemates.",
            category: "Academic",
            attendeeLimit: 40,
            currentAttendees: 32,
            latitude: 52.9525,
            longitude: -1.1530
        ),
    ]
}
