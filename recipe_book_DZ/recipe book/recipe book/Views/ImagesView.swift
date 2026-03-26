import SwiftUI

struct ImagesView: View {
    let imageStrings: [String]

    var body: some View {
        if !imageStrings.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(imageStrings, id: \.self) { str in
                        if let uiImage = stringToImage(str) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 200, height: 150)
                                .clipped()
                                .cornerRadius(10)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

#Preview {
    ImagesView(imageStrings: [])
}
