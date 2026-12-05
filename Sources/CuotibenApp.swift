import SwiftUI

@main
struct CuotibenApp: App {
    @StateObject private var store = QuestionStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}
