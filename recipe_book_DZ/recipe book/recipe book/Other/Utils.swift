import Foundation
import FirebaseFirestore
import UIKit
import SwiftUI


let ingredientUnits = ["g", "kg", "ml", "l", "tsp", "tbsp", "cup", "pcs", "oz", "lb"]
let timeUnits = ["min", "hr", "sec"]
let recipeTypes = ["Breakfast", "Lunch", "Dinner", "Snack", "Dessert", "Drink", "Other"]


func getUserById(id: String, users: [User]) -> User? {
    users.first { $0.id == id }
}


func imageToString(_ image: UIImage) -> String? {
    guard let data = image.jpegData(compressionQuality: 0.5) else { return nil }
    return data.base64EncodedString()
}

func stringToImage(_ string: String) -> UIImage? {
    guard let data = Data(base64Encoded: string) else { return nil }
    return UIImage(data: data)
}

extension Image {
    init?(base64String: String) {
        guard let uiImage = stringToImage(base64String) else { return nil }
        self.init(uiImage: uiImage)
    }
}

struct Preview {
    static let ingredient = Ingredient(
        id: "prev_ingredient",
        title: "Flour",
        amount: 200,
        unit: 0
    )

    static let recipeStep = RecipeStep(
        id: "prev_step",
        text: "Mix all ingredients together",
        time: 10,
        timeUnit: 0
    )

    static let recipe = Recipe(
        id: "prev_recipe",
        name: "Classic Burger",
        author: "John Doe",
        difficulty: 3,
        creatorId: "prev_user",
        created: Date().timeIntervalSince1970,
        timeToCookInSeconds: 1800,
        type: "Lunch",
        ingredients: [ingredient],
        steps: [recipeStep],
        imageStrings: []
    )

    static let user = User(
        id: "prev_user",
        name: "John Doe",
        email: "john@example.com",
        joined: Date().timeIntervalSince1970
    )

    static let note = RecipeCloudNote(
        id: "prev_recipe",
        creatorId: "prev_user",
        recipe: recipe,
        comment: "Delicious homemade burger!",
        created: Date().timeIntervalSince1970
    )
}
