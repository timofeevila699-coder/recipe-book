import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

class MainViewModel: ObservableObject {
    @Published var currentUserId: String = ""
    @Published var isSignedIn: Bool = false
    @Published var user: User?

    private var handler: AuthStateDidChangeListenerHandle?

    init() {
        handler = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                self?.currentUserId = user?.uid ?? ""
                self?.isSignedIn = user != nil
                if let uid = user?.uid {
                    self?.fetchUser(userId: uid)
                } else {
                    self?.user = nil
                }
            }
        }
    }

    deinit {
        if let handler = handler {
            Auth.auth().removeStateDidChangeListener(handler)
        }
    }

    func fetchUser(userId: String) {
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
}
