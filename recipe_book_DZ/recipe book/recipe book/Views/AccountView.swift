import SwiftUI
import FirebaseFirestore

struct AccountView: View {
    let userId: String

    @State private var allUsers: [User] = []
    @State private var allNotes: [RecipeCloudNote] = []

    var body: some View {
        TabView {
            RecipesView(userId: userId, allUsers: allUsers, allNotes: allNotes)
                .tabItem {
                    Label("My Recipes", systemImage: "book")
                }

            RecipeCloudView(currentUserId: userId, allUsers: allUsers)
                .tabItem {
                    Label("Cloud", systemImage: "icloud")
                }

            ProfileView(userId: userId, allNotes: allNotes)
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
        }
        .onAppear {
            fetchUsers()
            fetchNotes()
        }
    }

    private func fetchUsers() {
        Firestore.firestore()
            .collection("users")
            .addSnapshotListener { snapshot, _ in
                guard let documents = snapshot?.documents else { return }
                allUsers = documents.compactMap { doc -> User? in
                    try? JSONDecoder().decode(
                        User.self,
                        from: JSONSerialization.data(withJSONObject: doc.data())
                    )
                }
            }
    }

    private func fetchNotes() {
        Firestore.firestore()
            .collection("recipeCloudNotes")
            .addSnapshotListener { snapshot, _ in
                guard let documents = snapshot?.documents else { return }
                allNotes = documents.compactMap { doc -> RecipeCloudNote? in
                    try? JSONDecoder().decode(
                        RecipeCloudNote.self,
                        from: JSONSerialization.data(withJSONObject: doc.data())
                    )
                }
            }
    }
}
