// One society card from societies.json; sampleList mirrors that shape if the bundle file can’t be read.

import Foundation

struct SocietySummary: Identifiable, Hashable, Codable {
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
            name: "Photography Collective",
            category: "Arts",
            memberCount: 138,
            shortDescription: "Weekend walks around the canal quarter, darkroom tasters, and termly print swaps.",
            upcomingEvents: 3
        ),
        SocietySummary(
            id: UUID(),
            name: "Civil Engineering Forum",
            category: "Academic",
            memberCount: 94,
            shortDescription: "Site visits, CAD clinics, and employer panels focused on infrastructure and transport.",
            upcomingEvents: 4
        ),
        SocietySummary(
            id: UUID(),
            name: "Futsal Club",
            category: "Sport",
            memberCount: 61,
            shortDescription: "Indoor five-a-side leagues, mixed-ability training, and away fixtures in the Midlands.",
            upcomingEvents: 2
        ),
        SocietySummary(
            id: UUID(),
            name: "Start-up Studio",
            category: "Careers",
            memberCount: 77,
            shortDescription: "Lean canvas workshops, alumni office hours, and pitch nights with local founders.",
            upcomingEvents: 2
        ),
    ]
}
