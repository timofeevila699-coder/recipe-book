import SwiftUI
import FirebaseFirestore

struct ProfileView: View {
    let userId: String
    let allNotes: [RecipeCloudNote]

    @StateObject private var viewModel: ProfileViewModel
    @State private var userRecipes: [Recipe] = []
    @State private var listener: Any?

    init(userId: String, allNotes: [RecipeCloudNote]) {
        self.userId = userId
        self.allNotes = allNotes
        _viewModel = StateObject(wrappedValue: ProfileViewModel(userId: userId))
    }

    var body: some View {
        NavigationView {
            Group {
                if let user = viewModel.user {
                    profile(user: user)
                } else {
                    VStack(spacing: 20) {
                        ProgressView()
                        Text("Loading profile...")
                        accountActions
                    }
                    .padding()
                }
            }
            .navigationTitle("Profile")
        }
        .onAppear {
            fetchUserRecipes()
        }
    }

    private func profile(user: User) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 80, height: 80)
                    Text(String(user.name.prefix(1)).uppercased())
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

                VStack(spacing: 4) {
                    Text(user.name)
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text(user.email)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Joined \(formattedDate(user.joinedDate))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                if viewModel.isCurrentUserProfile() {
                    accountActions
                }

                let posts = viewModel.posts(recipes: userRecipes, notes: allNotes)
                if !posts.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Published Recipes")
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(posts) { recipe in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(recipe.name)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                RatingView(rating: .constant(recipe.difficulty), isEditable: false)
                                ImagesView(imageStrings: recipe.imageStrings)
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(10)
                            .shadow(radius: 2)
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
    }

    private var accountActions: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.signOut()
            } label: {
                Text("Sign Out")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }

            Button(role: .destructive) {
                viewModel.deleteAccount()
            } label: {
                Text("Delete Account")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .foregroundColor(.red)
                    .cornerRadius(10)
            }
        }
        .padding(.horizontal)
    }

    private func fetchUserRecipes() {
        Firestore.firestore()
            .collection("users")
            .document(userId)
            .collection("recipes")
            .addSnapshotListener { snapshot, _ in
                guard let documents = snapshot?.documents else { return }
                userRecipes = documents.compactMap { doc -> Recipe? in
                    try? JSONDecoder().decode(
                        Recipe.self,
                        from: JSONSerialization.data(withJSONObject: doc.data())
                    )
                }
            }
    }

    private func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }
}
