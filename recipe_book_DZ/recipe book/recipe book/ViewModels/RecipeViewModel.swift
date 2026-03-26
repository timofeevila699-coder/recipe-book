import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

class RecipeViewModel: ObservableObject {
    @Published var showWatchRecipe = false
    @Published var showEditRecipe = false
    @Published var showProfileView = false
    @Published var showPublishAlert = false
    @Published var showDeleteFromCloudAlert = false
    @Published var showDeleteRecipeAlert = false
    @Published var publishComment = ""

    private let db = Firestore.firestore()

    func likeNote(recipeId: String) {
        guard let currentUserId = Auth.auth().currentUser?.uid else { return }
        let likesRef = db
            .collection("recipeCloudNotes")
            .document(recipeId)
            .collection("likes")

        likesRef.getDocuments { [weak self] snapshot, _ in
            guard let documents = snapshot?.documents else { return }
            let likedUserIds = documents.map { $0.documentID }
            if likedUserIds.contains(currentUserId) {
                likesRef.document(currentUserId).delete()
            } else {
                let likeId = Id(id: currentUserId)
                if let data = try? likeId.asDictionary() {
                    likesRef.document(currentUserId).setData(data)
                }
            }
        }
    }

    func publishRecipe(_ recipe: Recipe, comment: String) {
        guard let currentUserId = Auth.auth().currentUser?.uid else { return }
        let note = RecipeCloudNote(
            id: recipe.id,
            creatorId: currentUserId,
            recipe: recipe,
            comment: comment,
            created: Date().timeIntervalSince1970
        )
        guard let data = try? note.asDictionary() else { return }
        db.collection("recipeCloudNotes").document(recipe.id).setData(data)
    }

    func removeFromCloud(recipeId: String) {
        db.collection("recipeCloudNotes").document(recipeId).delete()
    }

    func deleteRecipe(userId: String, recipeId: String) {
        db.collection("users")
            .document(userId)
            .collection("recipes")
            .document(recipeId)
            .delete()
    }
}
