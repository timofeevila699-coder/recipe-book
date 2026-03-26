import SwiftUI
import FirebaseCore

@main
struct recipe_bookApp: App {

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            MainView()
        }
    }
}
