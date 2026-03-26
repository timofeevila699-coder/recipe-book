import SwiftUI

struct IngredientView: View {
    @Binding var ingredient: Ingredient
    let deleteAction: () -> Void

    var body: some View {
        HStack {
            TextField("Name", text: $ingredient.title)
                .frame(maxWidth: .infinity)

            TextField("Amount", value: $ingredient.amount, format: .number)
                .keyboardType(.decimalPad)
                .frame(width: 70)

            Picker("Unit", selection: $ingredient.unit) {
                ForEach(0..<ingredientUnits.count, id: \.self) { i in
                    Text(ingredientUnits[i]).tag(i)
                }
            }
            .frame(width: 70)

            Button(role: .destructive) {
                deleteAction()
            } label: {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    Form {
        IngredientView(ingredient: .constant(Preview.ingredient), deleteAction: {})
    }
}
