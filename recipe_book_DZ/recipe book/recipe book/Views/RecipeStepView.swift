import SwiftUI

struct RecipeStepView: View {
    @Binding var recipeStep: RecipeStep
    let deleteAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Step")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button(role: .destructive) {
                    deleteAction()
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(.plain)
            }

            TextField("Instruction", text: $recipeStep.text, axis: .vertical)
                .lineLimit(3...6)

            HStack {
                TextField("Time", value: $recipeStep.time, format: .number)
                    .keyboardType(.decimalPad)
                    .frame(width: 70)

                Picker("Unit", selection: $recipeStep.timeUnit) {
                    ForEach(0..<timeUnits.count, id: \.self) { i in
                        Text(timeUnits[i]).tag(i)
                    }
                }
            }
        }
    }
}

#Preview {
    Form {
        RecipeStepView(recipeStep: .constant(Preview.recipeStep), deleteAction: {})
    }
}
