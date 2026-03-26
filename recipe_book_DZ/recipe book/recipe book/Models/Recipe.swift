import Foundation

struct Recipe: Codable, Identifiable {
    var id: String
    var name: String
    var author: String
    var difficulty: Int
    var creatorId: String
    var created: TimeInterval
    var timeToCookInSeconds: Double
    var type: String
    var ingredients: [Ingredient]
    var steps: [RecipeStep]
    var imageStrings: [String]

    init(
        id: String = UUID().uuidString,
        name: String = "",
        author: String = "",
        difficulty: Int = 1,
        creatorId: String = "",
        created: TimeInterval = Date().timeIntervalSince1970,
        timeToCookInSeconds: Double = 0,
        type: String = "Breakfast",
        ingredients: [Ingredient] = [],
        steps: [RecipeStep] = [],
        imageStrings: [String] = []
    ) {
        self.id = id
        self.name = name
        self.author = author
        self.difficulty = difficulty
        self.creatorId = creatorId
        self.created = created
        self.timeToCookInSeconds = timeToCookInSeconds
        self.type = type
        self.ingredients = ingredients
        self.steps = steps
        self.imageStrings = imageStrings
    }
    func getNote(from notes: [RecipeCloudNote]) -> RecipeCloudNote? {
        notes.first { $0.id == id }
    }

    var timeToCookString: String {
        let total = timeToCookInSeconds
        if total < 60 {
            return "\(Int(total)) sec"
        } else if total < 3600 {
            return "\(Int(total / 60)) min"
        } else {
            let hours = Int(total / 3600)
            let minutes = Int((total.truncatingRemainder(dividingBy: 3600)) / 60)
            if minutes == 0 {
                return "\(hours) hr"
            }
            return "\(hours) hr \(minutes) min"
        }
    }

    func showEditButton(currentUserId: String) -> Bool {
        creatorId == currentUserId
    }
}
