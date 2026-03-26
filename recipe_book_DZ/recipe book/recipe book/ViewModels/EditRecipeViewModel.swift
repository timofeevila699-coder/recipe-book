import Foundation
import Combine
import SwiftUI
import FirebaseAuth
import FirebaseFirestore

class EditRecipeViewModel: ObservableObject {
    @Published var recipe: Recipe
    @Published var errorMessage = ""
    @Published var selectedImages: [UIImage] = []
    @Published var showImagePicker = false

    private let db = Firestore.firestore()

    init(recipe: Recipe? = nil) {
        self.recipe = recipe ?? Recipe()
    }

    func updateData(recipeOptional: Recipe?) {
        if let existing = recipeOptional {
            recipe = existing
            selectedImages = existing.imageStrings.compactMap { stringToImage($0) }
        } else {
            recipe = Recipe()
            selectedImages = []
        }
    }

    func addIngredient() {
        recipe.ingredients.append(Ingredient())
    }

    func removeIngredient(at offsets: IndexSet) {
        recipe.ingredients.remove(atOffsets: offsets)
    }

    func addStep() {
        recipe.steps.append(RecipeStep())
    }

    func removeStep(at offsets: IndexSet) {
        recipe.steps.remove(atOffsets: offsets)
    }

    func addImage(_ image: UIImage) {
        selectedImages.append(image)
        if let str = imageToString(image) {
            recipe.imageStrings.append(str)
        }
    }

    func removeImage(at index: Int) {
        guard index < selectedImages.count else { return }
        selectedImages.remove(at: index)
        if index < recipe.imageStrings.count {
            recipe.imageStrings.remove(at: index)
        }
    }

    func canSave() -> Bool {
        errorMessage = ""
        guard !recipe.name.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a recipe name."
            return false
        }
        guard !recipe.ingredients.isEmpty else {
            errorMessage = "Please add at least one ingredient."
            return false
        }
        guard !recipe.steps.isEmpty else {
            errorMessage = "Please add at least one step."
            return false
        }
        return true
    }

    func save(oldRecipeOptional: Recipe?, userId: String, completion: @escaping (Bool) -> Void) {
        guard canSave() else {
            completion(false)
            return
        }

        guard let currentUserId = Auth.auth().currentUser?.uid else {
            errorMessage = "Not logged in."
            completion(false)
            return
        }

        let totalSeconds = recipe.steps.reduce(0.0) { $0 + $1.timeInSeconds }
        recipe.timeToCookInSeconds = totalSeconds

        recipe.creatorId = currentUserId

        if let old = oldRecipeOptional, old.name == recipe.name,
           old.difficulty == recipe.difficulty,
           old.type == recipe.type,
           old.ingredients.count == recipe.ingredients.count,
           old.steps.count == recipe.steps.count {
            completion(true)
            return
        }

        var newRecipe = recipe
        newRecipe.creatorId = currentUserId

        saveRecipe(newRecipe: newRecipe, oldRecipe: oldRecipeOptional, userId: userId, completion: completion)
    }

    private func saveRecipe(newRecipe: Recipe, oldRecipe: Recipe?, userId: String, completion: @escaping (Bool) -> Void) {
        guard let data = try? newRecipe.asDictionary() else {
            completion(false)
            return
        }

        let userRecipesRef = db
            .collection("users")
            .document(userId)
            .collection("recipes")
            .document(newRecipe.id)

        userRecipesRef.setData(data) { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                completion(false)
                return
            }

            self?.db.collection("recipeCloudNotes").document(newRecipe.id).getDocument { snapshot, _ in
                if snapshot?.exists == true {
                    self?.db.collection("recipeCloudNotes")
                        .document(newRecipe.id)
                        .updateData(["recipe": data])
                }
                completion(true)
            }
        }
    }
}
