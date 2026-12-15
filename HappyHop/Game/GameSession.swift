import SwiftUI
import Observation

/// Owns the game flow (home, playing, paused, game over) and connects the scene to
/// persistence, audio and haptics. SwiftUI views observe this object.
@MainActor
@Observable
final class GameSession: GameSceneDelegate {
    enum Phase: Equatable { case home, playing, paused, gameOver }

    private(set) var phase: Phase = .home
    private(set) var score = 0
    private(set) var coins = 0
    private(set) var isNewBest = false
    /// Non-nil while the 3-2-1 countdown after pausing is running.
    private(set) var countdown: Int?

    let store: ScoreManager
    @ObservationIgnored let scene: GameScene
    @ObservationIgnored private let audio: AudioManager
    @ObservationIgnored private let haptics = HapticsManager()
    @ObservationIgnored private var countdownTask: Task<Void, Never>?

    init(store: ScoreManager? = nil) {
        let store = store ?? ScoreManager()
        self.store = store
        audio = AudioManager(isEnabled: store.soundEnabled)
        scene = GameScene(size: CGSize(width: 844, height: 390))
        scene.gameDelegate = self
        audio.setMusicActive(true)
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-autoplay") {
            scene.autoplay = true
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(2))
                self?.play()
            }
        }
        #endif
    }

    // MARK: Actions from the UI

    func play() {
        cancelCountdown()
        audio.play(.tap)
        haptics.tap()
        score = 0
        coins = 0
        isNewBest = false
        phase = .playing
        audio.setMusicActive(true)
        scene.startGame()
    }

    func pause() {
        guard phase == .playing, scene.mode == .playing else { return }
        scene.pauseGame()
        phase = .paused
        audio.play(.tap)
        audio.setMusicActive(false)
    }

    func resume() {
        guard phase == .paused, countdown == nil else { return }
        audio.play(.tap)
        countdownTask = Task { [weak self] in
            for n in [3, 2, 1] {
                self?.countdown = n
                try? await Task.sleep(for: .milliseconds(700))
                if Task.isCancelled { return }
            }
            guard let self else { return }
            self.countdown = nil
            self.phase = .playing
            self.scene.resumeGame()
            self.audio.setMusicActive(true)
        }
    }

    func goHome() {
        cancelCountdown()
        audio.play(.tap)
        if phase == .paused {
            // Quitting mid-run still keeps the coins and a best score earned so far.
            store.submit(score: score, coins: coins)
        }
        phase = .home
        isNewBest = false
        scene.showMenu()
        audio.setMusicActive(true)
    }

    func toggleSound() {
        let enabled = !store.soundEnabled
        store.setSoundEnabled(enabled)
        audio.isEnabled = enabled
        audio.play(.tap)
    }

    /// Pauses automatically when the app leaves the foreground.
    func handleScenePhase(_ newPhase: ScenePhase) {
        if newPhase == .active {
            audio.setMusicActive(phase != .paused)
        } else {
            if countdown != nil { cancelCountdown() }
            if phase == .playing { pause() }
            audio.setMusicActive(false)
        }
    }

    private func cancelCountdown() {
        countdownTask?.cancel()
        countdownTask = nil
        countdown = nil
    }

    // MARK: GameSceneDelegate

    func gameScene(didUpdateScore score: Int, coins: Int) {
        if self.score != score { self.score = score }
        if self.coins != coins { self.coins = coins }
    }

    func gameSceneDidJump() {
        audio.play(.jump)
        haptics.jump()
    }

    func gameSceneDidCollectCoin() {
        audio.play(.coin)
        haptics.coin()
    }

    func gameSceneDidHit() {
        audio.play(.hit)
        haptics.crash()
    }

    func gameSceneDidFinish(score: Int, coins: Int) {
        guard phase == .playing || phase == .paused else { return }
        self.score = score
        self.coins = coins
        isNewBest = store.submit(score: score, coins: coins)
        phase = .gameOver
        if isNewBest {
            scene.celebrate()
            audio.play(.fanfare)
            haptics.celebrate()
        }
    }
}
