import SwiftUI

struct RecipesView: View {
    let userId: String
    let allUsers: [User]
    let allNotes: [RecipeCloudNote]

    @StateObject private var viewModel: RecipesViewModel
    @State private var showAddRecipe = false

    init(userId: String, allUsers: [User], allNotes: [RecipeCloudNote]) {
        self.userId = userId
        self.allUsers = allUsers
        self.allNotes = allNotes
        _viewModel = StateObject(wrappedValue: RecipesViewModel(userId: userId))
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.recipes) { recipe in
                    RecipeView(
                        recipe: recipe,
                        users: allUsers,
                        notes: allNotes,
                        currentUserId: userId
                    )
                }
            }
            .navigationTitle("My Recipes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddRecipe = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddRecipe) {
                EditRecipeView(recipeOptional: nil, userId: userId, onDismiss: {
                    showAddRecipe = false
                })
            }
        }
    }
}
