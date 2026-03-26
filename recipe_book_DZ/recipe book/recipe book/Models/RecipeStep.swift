import Foundation

struct RecipeStep: Codable, Identifiable {
    var id: String
    var text: String
    var time: Double
    var timeUnit: Int

    init(id: String = UUID().uuidString, text: String = "", time: Double = 0, timeUnit: Int = 0) {
        self.id = id
        self.text = text
        self.time = time
        self.timeUnit = timeUnit
    }

    var timeInSeconds: Double {
        switch timeUnit {
        case 0: return time * 60       
        case 1: return time * 3600
        default: return time
        }
    }
}
