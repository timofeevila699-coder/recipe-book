import SwiftUI

struct RatingView: View {
    @Binding var rating: Int
    let maxRating = 5
    let isEditable: Bool

    init(rating: Binding<Int>, isEditable: Bool = true) {
        _rating = rating
        self.isEditable = isEditable
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxRating, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .foregroundColor(star <= rating ? .yellow : .gray)
                    .onTapGesture {
                        if isEditable {
                            rating = star
                        }
                    }
            }
        }
    }
}

#Preview {
    RatingView(rating: .constant(3))
}
