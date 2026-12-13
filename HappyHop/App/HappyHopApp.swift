import SwiftUI

@main
struct HappyHopApp: App {
    @State private var session = GameSession()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)
        }
    }
}
