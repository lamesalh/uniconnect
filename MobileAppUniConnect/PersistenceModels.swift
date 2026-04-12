// SwiftData models: RSVPs and society joins survive app restarts; one profile row for Account editor.

import Foundation
import SwiftData

@Model
final class EventRSVPRecord {
    @Attribute(.unique) var eventId: String

    init(eventId: String) {
        self.eventId = eventId
    }
}

@Model
final class SocietyMembershipRecord {
    @Attribute(.unique) var societyIdString: String

    init(societyIdString: String) {
        self.societyIdString = societyIdString
    }
}

@Model
final class UserProfileRecord {
    @Attribute(.unique) var slot: String
    var fullName: String
    var course: String
    var yearOfStudy: String
    var bio: String

    init(
        slot: String = "default",
        fullName: String = "",
        course: String = "",
        yearOfStudy: String = "",
        bio: String = ""
    ) {
        self.slot = slot
        self.fullName = fullName
        self.course = course
        self.yearOfStudy = yearOfStudy
        self.bio = bio
    }
}

// Shared in-memory store for SwiftUI previews (matches the App schema).
enum PreviewModelContainer {
    static let inMemory: ModelContainer = {
        let schema = Schema([
            EventRSVPRecord.self,
            SocietyMembershipRecord.self,
            UserProfileRecord.self,
        ])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try! ModelContainer(for: schema, configurations: [configuration])
    }()
}
