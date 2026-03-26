import Foundation

struct Id: Codable, Identifiable {
    var id: String

    init(id: String = UUID().uuidString) {
        self.id = id
    }
}
