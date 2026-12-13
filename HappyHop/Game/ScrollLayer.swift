import SpriteKit

/// A horizontally tiling, wrapping layer used for parallax scrolling.
@MainActor
final class ScrollLayer {
    let node = SKNode()
    private let tileWidth: CGFloat
    private var offset: CGFloat = 0

    /// - Parameters:
    ///   - art: A seamless tile.
    ///   - anchorY: 0 anchors tiles at their bottom, 1 at their top.
    ///   - y: Position of the anchor in world space.
    init(art: Art, anchorY: CGFloat, y: CGFloat, z: CGFloat, viewWidth: CGFloat) {
        tileWidth = art.size.width
        node.position = CGPoint(x: 0, y: y)
        node.zPosition = z
        let count = Int(ceil(viewWidth / tileWidth)) + 1
        for i in 0..<count {
            let tile = art.sprite()
            tile.anchorPoint = CGPoint(x: 0, y: anchorY)
            // Slight overlap hides hairline seams between tiles.
            tile.position = CGPoint(x: CGFloat(i) * tileWidth - CGFloat(i) * 0.5, y: 0)
            node.addChild(tile)
        }
    }

    func scroll(by dx: CGFloat) {
        offset = (offset + dx).truncatingRemainder(dividingBy: tileWidth)
        node.position.x = -offset
    }
}
