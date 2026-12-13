import CoreGraphics
import Foundation

/// All gameplay constants in one place. Units are logical points and seconds.
enum Tuning {
    static let worldHeight: CGFloat = 400
    /// Y coordinate where characters and obstacles stand.
    static let groundY: CGFloat = 88
    /// Y coordinate of the top edge of the ground texture.
    static let groundTop: CGFloat = 92

    static let jumpVelocity: CGFloat = 770
    static let gravityUp: CGFloat = 2300
    static let gravityDown: CGFloat = 2900
    static let jumpBuffer: Double = 0.12

    static let playerHitSize = CGSize(width: 26, height: 36)
    /// Approximate time the bunny spends above a 40 pt obstacle during one jump.
    static let clearTime: CGFloat = 0.52

    /// One metre of score per this many points travelled.
    static let pointsPerMeter: CGFloat = 40
}

/// Difficulty curve: pure functions of elapsed play time.
enum Difficulty {
    static func speed(at t: Double) -> CGFloat {
        240 + 200 * CGFloat(1 - exp(-t / 100))
    }

    /// Multiplier on gaps: generous at first, easing to 1 at one minute.
    static func gapEase(at t: Double) -> CGFloat {
        if t < 30 { return 1.5 }
        if t < 60 { return 1.5 - 0.5 * CGFloat((t - 30) / 30) }
        return 1
    }

    static func gap(speed: CGFloat, elapsed: Double, roll: CGFloat) -> CGFloat {
        speed * (1.0 + roll * 0.8) * gapEase(at: elapsed)
    }

    static func kinds(at t: Double) -> [ObstacleKind] {
        t < 20 ? [.rock, .mushroom] : ObstacleKind.allCases
    }

    /// Pairs only appear after 45 s, and only when one jump can always clear them.
    static func allowsPair(at t: Double, speed: CGFloat, pairWidth: CGFloat) -> Bool {
        t >= 45 && pairWidth + 53 <= speed * Tuning.clearTime
    }
}
