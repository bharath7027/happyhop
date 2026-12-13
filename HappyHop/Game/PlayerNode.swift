import SpriteKit

/// The bunny. The node origin is at the bunny's feet.
@MainActor
final class PlayerNode: SKNode {
    private let body: SKSpriteNode
    private let earBack: SKSpriteNode
    private let earFront: SKSpriteNode
    private let footBack: SKSpriteNode
    private let footFront: SKSpriteNode
    private var phase: CGFloat = 0

    override init() {
        body = TextureFactory.bunnyBody.sprite()
        earBack = TextureFactory.bunnyEar.sprite()
        earFront = TextureFactory.bunnyEar.sprite()
        footBack = TextureFactory.bunnyFoot.sprite()
        footFront = TextureFactory.bunnyFoot.sprite()
        super.init()

        body.anchorPoint = CGPoint(x: 0.5, y: 0)
        body.position = CGPoint(x: 0, y: 6)
        addChild(body)

        let ears: [(SKSpriteNode, CGFloat, CGFloat, CGFloat)] = [(earBack, -9, 49, -0.2), (earFront, 9, 51, -0.1)]
        for (ear, x, y, z) in ears {
            ear.anchorPoint = CGPoint(x: 0.5, y: 0.08)
            ear.position = CGPoint(x: x, y: y)
            ear.zPosition = z
            body.addChild(ear)
        }
        footBack.zPosition = -0.1
        footFront.zPosition = 0.1
        footBack.color = UIColor(hex: 0xE87E9A)
        footBack.colorBlendFactor = 0.25
        addChild(footBack)
        addChild(footFront)
        applyPose(grounded: true, velocityY: 0)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    /// Drives the run cycle (on the ground) or the tucked jump pose (in the air).
    func animate(dt: CGFloat, grounded: Bool, velocityY: CGFloat, speed: CGFloat) {
        phase += dt * max(speed, 60) * 0.09
        applyPose(grounded: grounded, velocityY: velocityY)
    }

    private func applyPose(grounded: Bool, velocityY: CGFloat) {
        if grounded {
            let s = sin(phase), c = cos(phase)
            footBack.position = CGPoint(x: -8 + s * 9, y: 5 + max(0, c) * 5)
            footFront.position = CGPoint(x: 8 - s * 9, y: 5 + max(0, -c) * 5)
            body.position.y = 6 + abs(s) * 2.5
            let wiggle = 0.35 + sin(phase * 2) * 0.1
            earBack.zRotation = wiggle + 0.1
            earFront.zRotation = wiggle
        } else {
            footBack.position = CGPoint(x: -13, y: 10)
            footFront.position = CGPoint(x: 13, y: 8)
            body.position.y = 6
            let flap = 0.35 + velocityY * 0.0007
            earBack.zRotation = flap + 0.1
            earFront.zRotation = flap
        }
    }

    /// Quick squash and stretch that springs back to normal.
    func squash(x: CGFloat, y: CGFloat) {
        body.removeAction(forKey: "squash")
        let settle = SKAction.scaleX(to: 1, y: 1, duration: 0.18)
        settle.timingMode = .easeOut
        body.run(.sequence([.scaleX(to: x, y: y, duration: 0.06), settle]), withKey: "squash")
    }

    func flashHit() {
        body.run(.sequence([
            .colorize(with: UIColor(hex: 0xFF4D6D), colorBlendFactor: 0.55, duration: 0.05),
            .colorize(withColorBlendFactor: 0, duration: 0.3)
        ]))
    }

    func resetPose() {
        removeAllActions()
        body.removeAllActions()
        body.setScale(1)
        body.colorBlendFactor = 0
        zRotation = 0
        phase = 0
        applyPose(grounded: true, velocityY: 0)
    }
}
