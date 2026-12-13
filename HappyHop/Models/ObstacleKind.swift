import CoreGraphics

/// The kinds of obstacles the bunny has to jump over.
enum ObstacleKind: CaseIterable {
    case rock, mushroom, box

    /// Visual size in logical points.
    var size: CGSize {
        switch self {
        case .rock: return CGSize(width: 48, height: 36)
        case .mushroom: return CGSize(width: 44, height: 44)
        case .box: return CGSize(width: 42, height: 42)
        }
    }

    /// Forgiving collision box: inset from the visual size.
    var hitSize: CGSize {
        CGSize(width: size.width - 12, height: size.height - 6)
    }
}
