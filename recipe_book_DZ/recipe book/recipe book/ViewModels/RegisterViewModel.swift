import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

class RegisterViewModel: ObservableObject {
    @Published var name = ""
    @Published var email = ""
    @Published var password = ""
    @Published var errorMessage = ""

    init() {}

    func validate() -> Bool {
        errorMessage = ""
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter your name."
            return false
        }
        guard !email.trimmingCharacters(in: .whitespaces).isEmpty,
              email.contains("@") else {
            errorMessage = "Please enter a valid email."
            return false
        }
        guard !password.trimmingCharacters(in: .whitespaces).isEmpty,
              password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters."
            return false
        }
        return true
    }

    func register() {
        guard validate() else { return }
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            guard let userId = result?.user.uid else { return }
            let newUser = User(
                id: userId,
                name: self.name,
                email: self.email,
                joined: Date().timeIntervalSince1970
            )
            self.insertRecord(user: newUser)
        }
    }

    private func insertRecord(user: User) {
        let db = Firestore.firestore()
        guard let data = try? user.asDictionary() else { return }
        db.collection("users")
            .document(user.id)
            .setData(data)
    }
}
