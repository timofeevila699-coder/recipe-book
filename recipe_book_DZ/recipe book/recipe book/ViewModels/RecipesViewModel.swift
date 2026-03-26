import Foundation
import Combine
import FirebaseFirestore

class RecipesViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []

    private let userId: String
    private var listener: ListenerRegistration?

    init(userId: String) {
        self.userId = userId
        fetchRecipes()
    }

    deinit {
        listener?.remove()
    }

    func fetchRecipes() {
        listener = Firestore.firestore()
            .collection("users")
            .document(userId)
            .collection("recipes")
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let documents = snapshot?.documents else { return }
                self?.recipes = documents.compactMap { doc -> Recipe? in
                    try? JSONDecoder().decode(Recipe.self, from: JSONSerialization.data(withJSONObject: doc.data()))
                }
            }
    }
}
