import SwiftUI

struct WatchRecipeView: View {
    let recipe: Recipe
    let users: [User]

    var author: User? {
        getUserById(id: recipe.creatorId, users: users)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ImagesView(imageStrings: recipe.imageStrings)

                    VStack(alignment: .leading, spacing: 12) {
                        Text(recipe.name)
                            .font(.title)
                            .fontWeight(.bold)

                        RatingView(rating: .constant(recipe.difficulty), isEditable: false)

                        if let author = author {
                            Text("By \(author.name)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Divider()

                        details

                        Divider()

                        if !recipe.ingredients.isEmpty {
                            Text("Ingredients")
                                .font(.headline)
                            ForEach(recipe.ingredients) { ingredient in
                                HStack {
                                    Text("• \(ingredient.title)")
                                    Spacer()
                                    Text("\(ingredient.amount, specifier: "%.1f") \(ingredientUnits[ingredient.unit])")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }

                        Divider()

                        if !recipe.steps.isEmpty {
                            Text("Instructions")
                                .font(.headline)
                            ForEach(Array(recipe.steps.enumerated()), id: \.element.id) { index, step in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Step \(index + 1)")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    Text(step.text)
                                    if step.time > 0 {
                                        Text("⏱ \(step.time, specifier: "%.0f") \(timeUnits[step.timeUnit])")
                                            .font(.caption)
                                            .foregroundColor(.orange)
                                    }
                                }
                                .padding(.bottom, 4)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle(recipe.name)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var details: some View {
        HStack(spacing: 20) {
            Label(recipe.timeToCookString, systemImage: "clock")
            Label(recipe.type, systemImage: "fork.knife")
        }
        .font(.subheadline)
        .foregroundColor(.secondary)
    }
}

#Preview {
    WatchRecipeView(recipe: Preview.recipe, users: [Preview.user])
}
