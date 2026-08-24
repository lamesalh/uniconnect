import Foundation

struct SocietySummary: Identifiable, Hashable, Codable {
    let id: UUID
    let name: String
    let category: String
    let memberCount: Int
    let shortDescription: String
    var upcomingEvents: Int
}

extension SocietySummary {
    static let sampleList: [SocietySummary] = [
        SocietySummary(
            id: UUID(uuidString: "550E8400-E29B-41D4-A716-446655440001")!,
            name: "Photography Collective",
            category: "Arts",
            memberCount: 138,
            shortDescription: "Canal walks, film nights, and chill darkroom sessions — borrow a camera if you don’t own one yet.",
            upcomingEvents: 2
        ),
        SocietySummary(
            id: UUID(uuidString: "550E8400-E29B-41D4-A716-446655440002")!,
            name: "STEM Society",
            category: "Academic",
            memberCount: 156,
            shortDescription: "Coding cafés, hack-ish weekends (low pressure), and seniors who remember struggling with the same labs.",
            upcomingEvents: 2
        ),
    ]
}
