import SwiftUI
import SpriteKit

/// Hosts the SpriteKit scene full-screen and layers the right SwiftUI screen on top.
struct RootView: View {
    @Environment(GameSession.self) private var session
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            SpriteView(scene: session.scene, preferredFramesPerSecond: 60, options: [.ignoresSiblingOrder])
                .ignoresSafeArea()

            switch session.phase {
            case .home:
                HomeView().transition(.opacity)
            case .playing:
                HUDView().transition(.opacity)
            case .paused:
                HUDView(showPause: false)
                PauseView().transition(.opacity)
            case .gameOver:
                GameOverView().transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: session.phase)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onChange(of: scenePhase) { _, newPhase in
            session.handleScenePhase(newPhase)
        }
    }
}
