import Foundation
import Observation

/// Persists the high score, lifetime coins and sound preference locally.
@MainActor
@Observable
final class ScoreManager {
    private(set) var highScore: Int
    private(set) var totalCoins: Int
    private(set) var soundEnabled: Bool

    @ObservationIgnored private let defaults: UserDefaults

    private enum Key {
        static let highScore = "happyhop.highScore"
        static let totalCoins = "happyhop.totalCoins"
        static let soundEnabled = "happyhop.soundEnabled"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        highScore = defaults.integer(forKey: Key.highScore)
        totalCoins = defaults.integer(forKey: Key.totalCoins)
        soundEnabled = defaults.object(forKey: Key.soundEnabled) as? Bool ?? true
    }

    /// Records a finished run. Returns true when it beat the previous best.
    @discardableResult
    func submit(score: Int, coins: Int) -> Bool {
        totalCoins += coins
        defaults.set(totalCoins, forKey: Key.totalCoins)
        guard score > highScore else { return false }
        highScore = score
        defaults.set(score, forKey: Key.highScore)
        return true
    }

    func setSoundEnabled(_ enabled: Bool) {
        soundEnabled = enabled
        defaults.set(enabled, forKey: Key.soundEnabled)
    }
}
