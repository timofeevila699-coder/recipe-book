import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

class ProfileViewModel: ObservableObject {
    @Published var user: User?

    private let userId: String

    init(userId: String) {
        self.userId = userId
        fetchUser()
    }

    func fetchUser() {
        Firestore.firestore()
            .collection("users")
            .document(userId)
            .getDocument { [weak self] snapshot, _ in
                guard let data = snapshot?.data(),
                      let jsonData = try? JSONSerialization.data(withJSONObject: data),
                      let decoded = try? JSONDecoder().decode(User.self, from: jsonData) else { return }
                DispatchQueue.main.async {
                    self?.user = decoded
                }
            }
    }

    func posts(recipes: [Recipe], notes: [RecipeCloudNote]) -> [Recipe] {
        recipes.filter { recipe in
            recipe.creatorId == userId && notes.contains { $0.id == recipe.id }
        }
    }

    func isCurrentUserProfile() -> Bool {
        Auth.auth().currentUser?.uid == userId
    }

    func signOut() {
        try? Auth.auth().signOut()
    }

    func deleteAccount() {
        Auth.auth().currentUser?.delete()
    }
}
