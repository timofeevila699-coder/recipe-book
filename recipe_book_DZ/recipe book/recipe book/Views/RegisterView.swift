import SwiftUI

struct RegisterView: View {
    @StateObject private var viewModel = RegisterViewModel()

    var body: some View {
        VStack {
            HeaderView(title: "Recipe Book", subtitle: "Create your account")

            Form {
                if !viewModel.errorMessage.isEmpty {
                    Text(viewModel.errorMessage)
                        .foregroundColor(.red)
                }

                TextField("Name", text: $viewModel.name)
                    .autocorrectionDisabled()

                TextField("Email", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()

                SecureField("Password", text: $viewModel.password)

                Button {
                    viewModel.register()
                } label: {
                    Text("Create Account")
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.white)
                        .padding(.vertical, 8)
                        .background(Color.orange)
                        .cornerRadius(8)
                }
                .listRowBackground(Color.clear)
            }
        }
    }
}

#Preview {
    RegisterView()
}
