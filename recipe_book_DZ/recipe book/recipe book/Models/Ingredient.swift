import Foundation

struct Ingredient: Codable, Identifiable {
    var id: String
    var title: String
    var amount: Double
    var unit: Int

    init(id: String = UUID().uuidString, title: String = "", amount: Double = 0, unit: Int = 0) {
        self.id = id
        self.title = title
        self.amount = amount
        self.unit = unit
    }
}
