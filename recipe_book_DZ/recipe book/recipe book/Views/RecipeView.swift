import SwiftUI
import FirebaseAuth

struct RecipeView: View {
    let recipe: Recipe
    let users: [User]
    let notes: [RecipeCloudNote]
    let currentUserId: String

    @StateObject private var viewModel = RecipeViewModel()

    private var note: RecipeCloudNote? {
        recipe.getNote(from: notes)
    }

    private var isPublished: Bool {
        note != nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            recipeDescription
            if isPublished {
                noteDetails
            }
        }
        .padding(.vertical, 8)
        .contextMenu {
            Button {
                viewModel.showWatchRecipe = true
            } label: {
                Label("View Recipe", systemImage: "eye")
            }

            if recipe.showEditButton(currentUserId: currentUserId) {
                Button {
                    viewModel.showEditRecipe = true
                } label: {
                    Label("Edit Recipe", systemImage: "pencil")
                }
            }

            if isPublished {
                if recipe.creatorId == currentUserId {
                    Button(role: .destructive) {
                        viewModel.showDeleteFromCloudAlert = true
                    } label: {
                        Label("Remove from Cloud", systemImage: "icloud.slash")
                    }
                }
            } else {
                Button {
                    viewModel.showPublishAlert = true
                } label: {
                    Label("Publish to Cloud", systemImage: "icloud.and.arrow.up")
                }
            }

            Button(role: .destructive) {
                viewModel.showDeleteRecipeAlert = true
            } label: {
                Label("Delete Recipe", systemImage: "trash")
            }
        }
        .sheet(isPresented: $viewModel.showWatchRecipe) {
            WatchRecipeView(recipe: recipe, users: users)
        }
        .sheet(isPresented: $viewModel.showEditRecipe) {
            EditRecipeView(recipeOptional: recipe, userId: currentUserId, onDismiss: {
                viewModel.showEditRecipe = false
            })
        }
        .sheet(isPresented: $viewModel.showProfileView) {
            ProfileView(userId: recipe.creatorId, allNotes: notes)
        }
        .alert("Publish Recipe", isPresented: $viewModel.showPublishAlert) {
            TextField("Comment (optional)", text: $viewModel.publishComment)
            Button("Publish") {
                viewModel.publishRecipe(recipe, comment: viewModel.publishComment)
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Remove from Cloud?", isPresented: $viewModel.showDeleteFromCloudAlert) {
            Button("Remove", role: .destructive) {
                viewModel.removeFromCloud(recipeId: recipe.id)
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Delete Recipe?", isPresented: $viewModel.showDeleteRecipeAlert) {
            Button("Delete", role: .destructive) {
                viewModel.deleteRecipe(userId: currentUserId, recipeId: recipe.id)
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var recipeDescription: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(recipe.name)
                .font(.headline)
                .onTapGesture {
                    viewModel.showWatchRecipe = true
                }

            RatingView(rating: .constant(recipe.difficulty), isEditable: false)

            if let author = getUserById(id: recipe.creatorId, users: users) {
                Button {
                    viewModel.showProfileView = true
                } label: {
                    Text("By \(author.name)")
                        .font(.subheadline)
                        .foregroundColor(.orange)
                }
                .buttonStyle(.plain)
            }

            HStack {
                Label(recipe.timeToCookString, systemImage: "clock")
                Label(recipe.type, systemImage: "fork.knife")
            }
            .font(.caption)
            .foregroundColor(.secondary)

            ImagesView(imageStrings: recipe.imageStrings)
        }
    }

    private var noteDetails: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let comment = note?.comment, !comment.isEmpty {
                Text(comment)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .italic()
            }

            ReactionView(recipeId: recipe.id, currentUserId: currentUserId) {
                viewModel.likeNote(recipeId: recipe.id)
            }
        }
    }
}

#Preview {
    List {
        RecipeView(
            recipe: Preview.recipe,
            users: [Preview.user],
            notes: [Preview.note],
            currentUserId: "prev_user"
        )
    }
}
