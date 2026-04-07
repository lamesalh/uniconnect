//
//  SocietySummary.swift
//  MobileAppUniConnect
//
//  Created by lames on 06/04/2026.
//

import Foundation

struct SocietySummary: Identifiable, Hashable {
    let id: UUID
    let name: String
    let category: String
    let memberCount: Int
    let shortDescription: String
    let upcomingEvents: Int
}

extension SocietySummary {
    static let sampleList: [SocietySummary] = [
        SocietySummary(
            id: UUID(),
            name: "Photography Society",
            category: "Arts",
            memberCount: 142,
            shortDescription: "Weekly shoots, editing workshops, and exhibition planning.",
            upcomingEvents: 3
        ),
        SocietySummary(
            id: UUID(),
            name: "Engineering Society",
            category: "Academic",
            memberCount: 89,
            shortDescription: "Guest talks, design challenges, and collaborative build sessions.",
            upcomingEvents: 4
        ),
        SocietySummary(
            id: UUID(),
            name: "Badminton Club",
            category: "Sport",
            memberCount: 56,
            shortDescription: "Coached training, social matches, and inter-university fixtures.",
            upcomingEvents: 2
        ),
        SocietySummary(
            id: UUID(),
            name: "Entrepreneurship Network",
            category: "Careers",
            memberCount: 73,
            shortDescription: "Pitch practice and startup mentoring with alumni founders.",
            upcomingEvents: 2
        ),
    ]
}
