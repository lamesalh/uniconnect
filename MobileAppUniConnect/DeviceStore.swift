import Combine
import Foundation
import FirebaseFirestore

final class DeviceStore: ObservableObject {
    @Published private(set) var rsvpEventIds: Set<String>
    @Published private(set) var joinedSocietyIds: Set<UUID>
    @Published var profileFullName: String
    @Published var profileCourse: String
    @Published var profileYearOfStudy: String
    @Published var profileBio: String

    private let rsvpKey = "savedRsvpEventIds"
    private let joinedKey = "savedJoinedSocietyIds"
    private let nameKey = "userProfile.fullName"
    private let courseKey = "userProfile.course"
    private let yearKey = "userProfile.yearOfStudy"
    private let bioKey = "userProfile.bio"
    private let db = Firestore.firestore()
    private var activeUserId: String?
    private var isHydratingFromFirestore = false

    init() {
        let rsvpArray = UserDefaults.standard.stringArray(forKey: rsvpKey) ?? []
        rsvpEventIds = Set(rsvpArray)
        let joinedStrings = UserDefaults.standard.stringArray(forKey: joinedKey) ?? []
        joinedSocietyIds = Set(joinedStrings.compactMap(UUID.init))
        profileFullName = UserDefaults.standard.string(forKey: nameKey) ?? ""
        profileCourse = UserDefaults.standard.string(forKey: courseKey) ?? ""
        profileYearOfStudy = UserDefaults.standard.string(forKey: yearKey) ?? ""
        profileBio = UserDefaults.standard.string(forKey: bioKey) ?? ""
    }

    func isRSVPed(eventId: String) -> Bool { rsvpEventIds.contains(eventId) }

    func toggleRSVP(eventId: String) {
        var next = rsvpEventIds
        if next.contains(eventId) {
            next.remove(eventId)
        } else {
            next.insert(eventId)
        }
        rsvpEventIds = next
        UserDefaults.standard.set(Array(next), forKey: rsvpKey)
        persistUserState()
    }

    func isJoined(societyId: UUID) -> Bool { joinedSocietyIds.contains(societyId) }

    func toggleJoined(societyId: UUID) {
        var next = joinedSocietyIds
        if next.contains(societyId) {
            next.remove(societyId)
        } else {
            next.insert(societyId)
        }
        joinedSocietyIds = next
        UserDefaults.standard.set(next.map(\.uuidString), forKey: joinedKey)
        persistUserState()
    }

    func saveProfile(fullName: String, course: String, yearOfStudy: String, bio: String) {
        profileFullName = fullName
        profileCourse = course
        profileYearOfStudy = yearOfStudy
        profileBio = bio
        let d = UserDefaults.standard
        d.set(fullName, forKey: nameKey)
        d.set(course, forKey: courseKey)
        d.set(yearOfStudy, forKey: yearKey)
        d.set(bio, forKey: bioKey)
        persistUserState()
    }

    func bindSession(userId: String?) {
        activeUserId = userId
        guard let userId else { return }
        loadUserState(from: userId)
    }

    private func loadUserState(from userId: String) {
        db.collection("users").document(userId).getDocument { [weak self] snapshot, error in
            guard let self else { return }
            guard error == nil, let data = snapshot?.data() else { return }

            let remoteRsvps = (data["rsvpEventIds"] as? [String]) ?? []
            let remoteJoined = ((data["joinedSocietyIds"] as? [String]) ?? []).compactMap(UUID.init(uuidString:))
            let profile = data["profile"] as? [String: Any] ?? [:]

            self.isHydratingFromFirestore = true
            self.rsvpEventIds = Set(remoteRsvps)
            self.joinedSocietyIds = Set(remoteJoined)
            self.profileFullName = profile["fullName"] as? String ?? ""
            self.profileCourse = profile["course"] as? String ?? ""
            self.profileYearOfStudy = profile["yearOfStudy"] as? String ?? ""
            self.profileBio = profile["bio"] as? String ?? ""
            self.isHydratingFromFirestore = false

            let d = UserDefaults.standard
            d.set(Array(self.rsvpEventIds), forKey: self.rsvpKey)
            d.set(self.joinedSocietyIds.map(\.uuidString), forKey: self.joinedKey)
            d.set(self.profileFullName, forKey: self.nameKey)
            d.set(self.profileCourse, forKey: self.courseKey)
            d.set(self.profileYearOfStudy, forKey: self.yearKey)
            d.set(self.profileBio, forKey: self.bioKey)
        }
    }

    private func persistUserState() {
        guard !isHydratingFromFirestore, let userId = activeUserId else { return }

        let payload: [String: Any] = [
            "rsvpEventIds": Array(rsvpEventIds).sorted(),
            "joinedSocietyIds": joinedSocietyIds.map(\.uuidString).sorted(),
            "profile": [
                "fullName": profileFullName,
                "course": profileCourse,
                "yearOfStudy": profileYearOfStudy,
                "bio": profileBio
            ],
            "updatedAt": FieldValue.serverTimestamp()
        ]

        db.collection("users").document(userId).setData(payload, merge: true)
    }
}
