import Foundation

struct User: Codable, Identifiable {
    var id: String
    var name: String
    var email: String
    var joined: TimeInterval

    var joinedDate: Date {
        Date(timeIntervalSince1970: joined)
    }
}
