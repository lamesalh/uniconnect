// One row from events.json — Codable keys match the file; optional lat/long power the Map tab and distance line.

import CoreLocation
import Foundation

struct EventItem: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let societyName: String
    let dateSummary: String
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
}

extension EventItem {
    static let sampleFeed: [EventItem] = [
        EventItem(
            id: "sample-freshers-market",
            title: "Campus societies fair",
            societyName: "Students' Guild",
            dateSummary: "Wed 24 Sep, 11:00",
            locationSummary: "Main quad, city campus",
            details: "Meet committee members from sports clubs, subject societies, and volunteering groups. Trams stop nearby; indoor backup if the weather turns.",
            category: "Campus",
            attendeeLimit: 520,
            currentAttendees: 340,
            latitude: 52.9538,
            longitude: -1.1542
        ),
        EventItem(
            id: "sample-python-lab",
            title: "Intro coding lab",
            societyName: "STEM Society",
            dateSummary: "Mon 29 Sep, 17:30",
            locationSummary: "Computing lab block",
            details: "Hands-on session on variables, lists, and reading simple datasets. Laptops provided; bring your student card for room access.",
            category: "Academic",
            attendeeLimit: 72,
            currentAttendees: 58,
            latitude: 52.9525,
            longitude: -1.1530
        ),
        EventItem(
            id: "sample-parkrun-style",
            title: "Community 5K social run",
            societyName: "Running Club",
            dateSummary: "Sat 4 Oct, 09:30",
            locationSummary: "Riverside path meeting point",
            details: "Easy pace, all welcome. Route stays on lit paths; marshals at junctions. Optional brunch nearby after the finish.",
            category: "Sport",
            attendeeLimit: 180,
            currentAttendees: 96,
            latitude: 52.9480,
            longitude: -1.1450
        ),
        EventItem(
            id: "sample-portfolio-clinic",
            title: "Portfolio feedback studio",
            societyName: "Creative Arts Society",
            dateSummary: "Thu 9 Oct, 15:00",
            locationSummary: "Studio wing, arts building",
            details: "Short desk crits for placement and internship applications. Bring a PDF or sketchbook; slots are first-come on the day.",
            category: "Careers",
            attendeeLimit: 44,
            currentAttendees: 31,
            latitude: 52.9555,
            longitude: -1.1580
        ),
    ]
}
