import SwiftUI

struct RecipeCloudView: View {
    let currentUserId: String
    let allUsers: [User]

    @StateObject private var viewModel = RecipeCloudViewModel()

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.notes) { note in
                    RecipeView(
                        recipe: note.recipe,
                        users: allUsers,
                        notes: viewModel.notes,
                        currentUserId: currentUserId
                    )
                }
            }
            .navigationTitle("Recipe Cloud")
        }
    }
}
