import SwiftUI

struct MainView: View {
    @StateObject private var viewModel = MainViewModel()

    var body: some View {
        if viewModel.isSignedIn {
            AccountView(userId: viewModel.currentUserId)
        } else {
            TabView {
                LoginView()
                    .tabItem {
                        Label("Login", systemImage: "person.fill")
                    }
                RegisterView()
                    .tabItem {
                        Label("Register", systemImage: "person.badge.plus")
                    }
            }
        }
    }
}

#Preview {
    MainView()
}
