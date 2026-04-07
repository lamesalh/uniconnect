//
//  EventItem.swift
//  MobileAppUniConnect
//
//  Created by lames on 06/04/2026.
//

import Foundation

struct EventItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let societyName: String
    let dateSummary: String
    let locationSummary: String
    let details: String
    let category: String
    let attendeeLimit: Int
    let currentAttendees: Int
}

extension EventItem {
    static let sampleFeed: [EventItem] = [
        EventItem(
            id: UUID(),
            title: "Welcome Fair",
            societyName: "Students Union",
            dateSummary: "21 Sep, 12:00",
            locationSummary: "City Campus Quad",
            details: "Meet clubs and societies, explore stalls, and register your interests for the new term.",
            category: "Campus",
            attendeeLimit: 450,
            currentAttendees: 301
        ),
        EventItem(
            id: UUID(),
            title: "Beginners Python",
            societyName: "Computing Society",
            dateSummary: "25 Sep, 18:30",
            locationSummary: "MAE Lab",
            details: "Practical introduction to core Python syntax with guided exercises for first-year students.",
            category: "Academic",
            attendeeLimit: 80,
            currentAttendees: 66
        ),
        EventItem(
            id: UUID(),
            title: "Charity Run",
            societyName: "Athletics Club",
            dateSummary: "02 Oct, 09:00",
            locationSummary: "Sports Centre",
            details: "5K campus run supporting local charities. Open to all ability levels with warm-up guidance.",
            category: "Sport",
            attendeeLimit: 220,
            currentAttendees: 128
        ),
        EventItem(
            id: UUID(),
            title: "Portfolio Reviews",
            societyName: "Design Society",
            dateSummary: "03 Oct, 16:00",
            locationSummary: "Creative Studio",
            details: "Peer and committee-led portfolio reviews for students preparing placements and internships.",
            category: "Careers",
            attendeeLimit: 50,
            currentAttendees: 35
        ),
    ]
}
