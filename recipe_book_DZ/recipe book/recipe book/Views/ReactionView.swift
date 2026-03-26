import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ReactionView: View {
    let recipeId: String
    let currentUserId: String
    let onImageTap: () -> Void

    @State private var likeIds: [String] = []

    private var hasLiked: Bool {
        likeIds.contains(currentUserId)
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: hasLiked ? "hand.thumbsup.fill" : "hand.thumbsup")
                .foregroundColor(hasLiked ? .red : .gray)
                .onTapGesture {
                    onImageTap()
                }

            if !likeIds.isEmpty {
                Text("\(likeIds.count)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .onAppear {
            fetchLikes()
        }
    }

    private func fetchLikes() {
        Firestore.firestore()
            .collection("recipeCloudNotes")
            .document(recipeId)
            .collection("likes")
            .addSnapshotListener { snapshot, _ in
                likeIds = snapshot?.documents.map { $0.documentID } ?? []
            }
    }
}
