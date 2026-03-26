import SwiftUI
import PhotosUI

struct EditRecipeView: View {
    let recipeOptional: Recipe?
    let userId: String
    let onDismiss: () -> Void

    @StateObject private var viewModel = EditRecipeViewModel()
    @State private var selectedPhotoItem: PhotosPickerItem?

    var body: some View {
        NavigationView {
            Form {
                if !viewModel.errorMessage.isEmpty {
                    Text(viewModel.errorMessage)
                        .foregroundColor(.red)
                }

                Section("Recipe Info") {
                    TextField("Recipe Name", text: $viewModel.recipe.name)

                    HStack {
                        Text("Difficulty")
                        Spacer()
                        RatingView(rating: $viewModel.recipe.difficulty)
                    }

                    Picker("Type", selection: $viewModel.recipe.type) {
                        ForEach(recipeTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                }

                Section {
                    ingredients
                } header: {
                    HStack {
                        Text("Ingredients")
                        Spacer()
                        Button {
                            viewModel.addIngredient()
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }

                Section {
                    steps
                } header: {
                    HStack {
                        Text("Steps")
                        Spacer()
                        Button {
                            viewModel.addStep()
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }

                Section("Photos") {
                    images
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label("Add Photo", systemImage: "photo")
                    }
                    .onChange(of: selectedPhotoItem) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self),
                               let uiImage = UIImage(data: data) {
                                viewModel.addImage(uiImage)
                            }
                        }
                    }
                }
            }
            .navigationTitle(recipeOptional == nil ? "New Recipe" : "Edit Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        onDismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        viewModel.save(oldRecipeOptional: recipeOptional, userId: userId) { success in
                            if success {
                                onDismiss()
                            }
                        }
                    }
                }
            }
            .onAppear {
                viewModel.updateData(recipeOptional: recipeOptional)
            }
        }
    }

    @ViewBuilder
    private var ingredients: some View {
        ForEach($viewModel.recipe.ingredients) { $ingredient in
            IngredientView(ingredient: $ingredient) {
                if let index = viewModel.recipe.ingredients.firstIndex(where: { $0.id == ingredient.id }) {
                    viewModel.removeIngredient(at: IndexSet(integer: index))
                }
            }
        }
    }

    @ViewBuilder
    private var steps: some View {
        ForEach($viewModel.recipe.steps) { $step in
            RecipeStepView(recipeStep: $step) {
                if let index = viewModel.recipe.steps.firstIndex(where: { $0.id == step.id }) {
                    viewModel.removeStep(at: IndexSet(integer: index))
                }
            }
        }
    }

    @ViewBuilder
    private var images: some View {
        if !viewModel.selectedImages.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(viewModel.selectedImages.indices, id: \.self) { i in
                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: viewModel.selectedImages[i])
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 80)
                                .clipped()
                                .cornerRadius(8)

                            Button {
                                viewModel.removeImage(at: i)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.white)
                                    .background(Color.black.opacity(0.5))
                                    .clipShape(Circle())
                            }
                            .padding(4)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    EditRecipeView(recipeOptional: nil, userId: "preview_user", onDismiss: {})
}
