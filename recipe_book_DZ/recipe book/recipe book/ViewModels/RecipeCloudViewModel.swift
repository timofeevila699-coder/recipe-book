import Foundation
import Combine
import FirebaseFirestore

class RecipeCloudViewModel: ObservableObject {
    @Published var notes: [RecipeCloudNote] = []

    private var listener: ListenerRegistration?

    init() {
        fetchNotes()
    }

    deinit {
        listener?.remove()
    }

    func fetchNotes() {
        listener = Firestore.firestore()
            .collection("recipeCloudNotes")
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let documents = snapshot?.documents else { return }
                self?.notes = documents.compactMap { doc -> RecipeCloudNote? in
                    try? JSONDecoder().decode(RecipeCloudNote.self, from: JSONSerialization.data(withJSONObject: doc.data()))
                }
            }
    }
}
