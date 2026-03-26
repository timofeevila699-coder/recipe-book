import Foundation
import FirebaseFirestore
import FirebaseAuth

struct RecipeCloudNote: Codable, Identifiable {
    var id: String
    var creatorId: String
    var recipe: Recipe
    var comment: String
    var created: TimeInterval

    init(
        id: String = UUID().uuidString,
        creatorId: String = "",
        recipe: Recipe = Recipe(),
        comment: String = "",
        created: TimeInterval = Date().timeIntervalSince1970
    ) {
        self.id = id
        self.creatorId = creatorId
        self.recipe = recipe
        self.comment = comment
        self.created = created
    }

    func saveToMyRecipes(currentUserId: String) {
        let db = Firestore.firestore()

        let savingId = Id()
        if let data = try? savingId.asDictionary() {
            db.collection("recipeCloudNotes")
                .document(id)
                .collection("savings")
                .document(savingId.id)
                .setData(data)
        }

        if let recipeData = try? recipe.asDictionary() {
            db.collection("users")
                .document(currentUserId)
                .collection("recipes")
                .document(recipe.id)
                .setData(recipeData)
        }
    }
}
