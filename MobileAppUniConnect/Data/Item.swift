import FirebaseFirestore
import Foundation

struct Item: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var description: String

    init(id: String? = nil, name: String, description: String) {
        _id = DocumentID(wrappedValue: id)
        self.name = name
        self.description = description
    }
}
