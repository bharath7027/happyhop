import SwiftUI
import UIKit

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: alpha)
    }
}

/// Soft pastel palette shared by SpriteKit art and SwiftUI.
enum Palette {
    static let skyTop = UIColor(hex: 0x7CC4FA)
    static let skyBottom = UIColor(hex: 0xE6F5FF)
    static let coral = UIColor(hex: 0xFF8FA3)
    static let coralDark = UIColor(hex: 0xF2627F)
    static let ink = UIColor(hex: 0x4A3B5C)
    static let gold = UIColor(hex: 0xFFD34E)
    static let goldDark = UIColor(hex: 0xF0A71B)
    static let mint = UIColor(hex: 0x7FD18B)
    static let sky = UIColor(hex: 0x5BB5F5)
    static let lavender = UIColor(hex: 0xB9A6F2)
    static let peach = UIColor(hex: 0xFFC6A0)

    static let confetti: [UIColor] = [coral, gold, mint, sky, lavender, peach]
}
