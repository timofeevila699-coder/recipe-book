import Foundation
import Combine
import FirebaseAuth

class AccountViewModel: ObservableObject {
    let userId: String

    init(userId: String) {
        self.userId = userId
    }
}
