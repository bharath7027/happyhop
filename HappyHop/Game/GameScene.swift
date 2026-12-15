import SpriteKit

/// Callbacks from the scene to whoever owns the game (see `GameSession`).
@MainActor
protocol GameSceneDelegate: AnyObject {
    func gameScene(didUpdateScore score: Int, coins: Int)
    func gameSceneDidJump()
    func gameSceneDidCollectCoin()
    /// Immediate: the bunny just hit something.
    func gameSceneDidHit()
    /// A moment later, once the crash animation has played.
    func gameSceneDidFinish(score: Int, coins: Int)
}

/// The SpriteKit world: parallax backdrop, the bunny, obstacles and coins.
///
/// Everything is laid out in a logical space that is always `Tuning.worldHeight` tall.
/// The `world` node is scaled to fit, so every device shows the same vertical composition.
final class GameScene: SKScene {
    enum Mode { case menu, playing, paused, over }

    weak var gameDelegate: GameSceneDelegate?
    private(set) var mode: Mode = .menu
    #if DEBUG
    /// Debug bot for automated screenshots (launch argument -autoplay). Not in Release builds.
    var autoplay = false
    #endif

    // Node tree
    private let world = SKNode()
    private let backdrop = SKNode()
    private let gameLayer = SKNode()
    private let fxLayer = SKNode()
    private let player = PlayerNode()
    private let playerShadow = TextureFactory.shadow.sprite()

    // Backdrop
    private var farHills: ScrollLayer?
    private var midHills: ScrollLayer?
    private var nearHills: ScrollLayer?
    private var groundLayer: ScrollLayer?
    private var clouds: [(node: SKSpriteNode, drift: CGFloat)] = []
    private var viewWidth: CGFloat = 0

    // Run state
    private var lastTime: TimeInterval = 0
    private var runSpeed: CGFloat = 0
    private var elapsed: Double = 0
    private var distance: CGFloat = 0
    private var nextSpawn: CGFloat = 380
    private var score = 0
    private var coinCount = 0

    // Player state
    private var playerX: CGFloat = 0
    private var targetX: CGFloat = 0
    private var playerScale: CGFloat = 1.6
    private var targetScale: CGFloat = 1.6
    private var height: CGFloat = 0
    private var velocityY: CGFloat = 0
    private var grounded = true
    private var jumpBuffer: Double = 0
    private var menuHopTimer: Double = 1

    private struct Obstacle {
        let node: SKSpriteNode
        let kind: ObstacleKind
    }
    private var obstacles: [Obstacle] = []
    private var coinNodes: [SKSpriteNode] = []

    // MARK: Setup

    override init(size: CGSize) {
        super.init(size: size)
        anchorPoint = .zero
        scaleMode = .resizeFill
        backgroundColor = Palette.skyBottom

        addChild(world)
        backdrop.zPosition = 0
        gameLayer.zPosition = 8
        fxLayer.zPosition = 12
        playerShadow.zPosition = 9
        player.zPosition = 10
        [backdrop, gameLayer, playerShadow, player, fxLayer].forEach(world.addChild)

        relayout()
        showMenu()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        relayout()
    }

    private var playX: CGFloat { min(150, viewWidth * 0.25) }
    private var menuX: CGFloat { viewWidth * 0.74 }

    private func relayout() {
        guard size.width > 0, size.height > 0 else { return }
        let k = size.height / Tuning.worldHeight
        world.setScale(k)
        let width = size.width / k
        guard abs(width - viewWidth) > 0.5 else { return }
        viewWidth = width
        buildBackdrop()
        if mode == .menu { targetX = menuX; playerX = menuX } else { targetX = playX }
    }

    private func buildBackdrop() {
        backdrop.removeAllChildren()
        clouds.removeAll()

        let sky = TextureFactory.sky.sprite()
        sky.size = CGSize(width: viewWidth + 4, height: Tuning.worldHeight)
        sky.anchorPoint = .zero
        sky.position = CGPoint(x: -2, y: 0)
        sky.zPosition = 0
        backdrop.addChild(sky)

        let sun = TextureFactory.sun.sprite()
        sun.position = CGPoint(x: viewWidth * 0.8, y: 318)
        sun.zPosition = 1
        sun.run(.repeatForever(.sequence([.scale(to: 1.06, duration: 3).easeInOut(),
                                          .scale(to: 1.0, duration: 3).easeInOut()])))
        backdrop.addChild(sun)

        for i in 0..<6 {
            let art = TextureFactory.clouds[i % TextureFactory.clouds.count]
            let cloud = art.sprite()
            cloud.position = CGPoint(x: CGFloat.random(in: 0...viewWidth), y: CGFloat.random(in: 215...365))
            cloud.setScale(CGFloat.random(in: 0.55...1.1))
            cloud.alpha = CGFloat.random(in: 0.75...0.95)
            cloud.zPosition = 2
            backdrop.addChild(cloud)
            clouds.append((cloud, CGFloat.random(in: 5...16)))
        }

        let far = ScrollLayer(art: TextureFactory.farHills, anchorY: 0, y: Tuning.groundY - 6, z: 3, viewWidth: viewWidth)
        let mid = ScrollLayer(art: TextureFactory.midHills, anchorY: 0, y: Tuning.groundY - 8, z: 4, viewWidth: viewWidth)
        let near = ScrollLayer(art: TextureFactory.nearHills, anchorY: 0, y: Tuning.groundY - 10, z: 5, viewWidth: viewWidth)
        let ground = ScrollLayer(art: TextureFactory.ground, anchorY: 1, y: Tuning.groundTop, z: 6, viewWidth: viewWidth)
        [far, mid, near, ground].forEach { backdrop.addChild($0.node) }
        farHills = far; midHills = mid; nearHills = near; groundLayer = ground
    }

    // MARK: Mode control (called by GameSession)

    func showMenu() {
        resetRun()
        mode = .menu
        targetX = menuX
        playerX = menuX
        targetScale = 1.6
        playerScale = 1.6
        world.isPaused = false
        lastTime = 0
    }

    func startGame() {
        resetRun()
        mode = .playing
        targetX = playX
        targetScale = 1
        world.isPaused = false
        lastTime = 0
        gameDelegate?.gameScene(didUpdateScore: 0, coins: 0)
    }

    func pauseGame() {
        guard mode == .playing else { return }
        mode = .paused
        world.isPaused = true
    }

    func resumeGame() {
        guard mode == .paused else { return }
        mode = .playing
        world.isPaused = false
        lastTime = 0
    }

    private func resetRun() {
        obstacles.forEach { $0.node.removeFromParent() }
        obstacles.removeAll()
        coinNodes.forEach { $0.removeFromParent() }
        coinNodes.removeAll()
        fxLayer.removeAllChildren()
        world.removeAction(forKey: "shake")
        world.position = .zero
        removeAction(forKey: "finish")
        elapsed = 0
        distance = 0
        nextSpawn = 380
        score = 0
        coinCount = 0
        height = 0
        velocityY = 0
        grounded = true
        jumpBuffer = 0
        menuHopTimer = 1
        player.resetPose()
    }

    // MARK: Input

    #if os(iOS)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard mode == .playing else { return }
        if grounded {
            jump()
        } else {
            jumpBuffer = Tuning.jumpBuffer
        }
    }
    #endif

    private func jump(power: CGFloat = Tuning.jumpVelocity, announce: Bool = true) {
        velocityY = power
        grounded = false
        jumpBuffer = 0
        player.squash(x: 0.82, y: 1.22)
        puff(at: CGPoint(x: playerX - 6, y: Tuning.groundY), count: 3)
        if announce { gameDelegate?.gameSceneDidJump() }
    }

    // MARK: Update loop

    override func update(_ currentTime: TimeInterval) {
        guard viewWidth > 0 else { return }
        if mode == .paused {
            lastTime = 0
            return
        }
        let raw = lastTime == 0 ? 0 : currentTime - lastTime
        lastTime = currentTime
        let dt = min(max(raw, 0), 1.0 / 30.0)
        guard dt > 0 else { return }
        let d = CGFloat(dt)

        updateSpeed(d)
        let dx = runSpeed * d
        scrollBackdrop(dx: dx, dt: d)
        updatePlayerPlacement(d)

        if mode == .playing {
            elapsed += dt
            distance += dx
            let newScore = Int(distance / Tuning.pointsPerMeter)
            if newScore != score {
                score = newScore
                gameDelegate?.gameScene(didUpdateScore: score, coins: coinCount)
            }
            if distance >= nextSpawn { spawnGroup() }
        } else if mode == .menu {
            menuHopTimer -= dt
            if menuHopTimer <= 0 && grounded {
                menuHopTimer = 1.6
                jump(power: 430, announce: false)
            }
        }

        #if DEBUG
        if autoplay && mode == .playing && grounded,
           obstacles.contains(where: { $0.node.position.x > playerX && $0.node.position.x - playerX < runSpeed * 0.30 + 20 }) {
            jump()
        }
        #endif
        moveObjects(dx: dx)
        stepPlayerPhysics(d)
        if mode == .playing { checkCollisions() }
        player.animate(dt: d, grounded: grounded, velocityY: velocityY, speed: runSpeed)
    }

    private func updateSpeed(_ d: CGFloat) {
        let target: CGFloat
        switch mode {
        case .menu: target = 120
        case .playing: target = Difficulty.speed(at: elapsed)
        case .over: target = 0
        case .paused: return
        }
        runSpeed += (target - runSpeed) * min(1, d * (mode == .over ? 7 : 3))
        if mode == .over && runSpeed < 1 { runSpeed = 0 }
    }

    private func scrollBackdrop(dx: CGFloat, dt: CGFloat) {
        farHills?.scroll(by: dx * 0.05)
        midHills?.scroll(by: dx * 0.12)
        nearHills?.scroll(by: dx * 0.25)
        groundLayer?.scroll(by: dx)
        for i in clouds.indices {
            let node = clouds[i].node
            node.position.x -= clouds[i].drift * dt + dx * 0.03
            if node.position.x < -100 {
                node.position.x = viewWidth + 100
                node.position.y = CGFloat.random(in: 215...365)
            }
        }
    }

    private func updatePlayerPlacement(_ d: CGFloat) {
        let ease = min(1, d * 5)
        playerX += (targetX - playerX) * ease
        playerScale += (targetScale - playerScale) * ease
        player.setScale(playerScale)
        player.position = CGPoint(x: playerX, y: Tuning.groundY + height * playerScale)
        playerShadow.position = CGPoint(x: playerX, y: Tuning.groundY - 3)
        let lift = 1 - min(1, height / 160) * 0.5
        playerShadow.setScale(playerScale * lift)
        playerShadow.alpha = lift
    }

    private func stepPlayerPhysics(_ d: CGFloat) {
        guard !grounded else { return }
        velocityY -= (velocityY > 0 ? Tuning.gravityUp : Tuning.gravityDown) * d
        height += velocityY * d
        jumpBuffer -= Double(d)
        if height <= 0 {
            height = 0
            let impact = -velocityY
            velocityY = 0
            grounded = true
            if mode != .over {
                player.squash(x: 1.22, y: 0.82)
                if impact > 300 { puff(at: CGPoint(x: playerX, y: Tuning.groundY), count: 3) }
                if mode == .playing && jumpBuffer > 0 { jump() }
            }
        }
    }

    private func moveObjects(dx: CGFloat) {
        for o in obstacles { o.node.position.x -= dx }
        obstacles.removeAll { o in
            guard o.node.position.x < -80 else { return false }
            o.node.removeFromParent()
            return true
        }
        for c in coinNodes { c.position.x -= dx }
        coinNodes.removeAll { c in
            guard c.position.x < -60 else { return false }
            c.removeFromParent()
            return true
        }
    }

    // MARK: Spawning

    private func spawnGroup() {
        let overshoot = distance - nextSpawn
        let startX = viewWidth + 70 - overshoot

        var group: [ObstacleKind] = [Difficulty.kinds(at: elapsed).randomElement() ?? .rock]
        if Double.random(in: 0...1) < 0.3 {
            let second = Difficulty.kinds(at: elapsed).randomElement() ?? .rock
            let width = group[0].size.width + second.size.width + 4
            if Difficulty.allowsPair(at: elapsed, speed: runSpeed, pairWidth: width) { group.append(second) }
        }

        var cursor = startX
        for kind in group {
            let node = kind.art.sprite()
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            node.position = CGPoint(x: cursor + kind.size.width / 2, y: Tuning.groundY - 3)
            node.zPosition = 0
            gameLayer.addChild(node)
            obstacles.append(Obstacle(node: node, kind: kind))
            cursor += kind.size.width + 4
        }
        let groupWidth = cursor - 4 - startX
        let center = startX + groupWidth / 2

        let gap = Difficulty.gap(speed: runSpeed, elapsed: elapsed, roll: CGFloat.random(in: 0...1))
        nextSpawn += groupWidth + gap

        // Coin arc above the obstacles, reachable at the top of a jump.
        if Double.random(in: 0...1) < 0.6 {
            for i in 0..<5 {
                let t = CGFloat(i - 2) / 2
                addCoin(at: CGPoint(x: center + t * (40 + groupWidth * 0.5),
                                    y: Tuning.groundY + 64 + (1 - t * t) * 40))
            }
        }
        // Low coin row in the open stretch between obstacles.
        if gap > 280 && Double.random(in: 0...1) < 0.4 {
            let count = Int.random(in: 3...4)
            let rowStart = startX + groupWidth + 70
            for i in 0..<count {
                addCoin(at: CGPoint(x: rowStart + CGFloat(i) * 36, y: Tuning.groundY + 30))
            }
        }
    }

    private func addCoin(at point: CGPoint) {
        let coin = TextureFactory.coin.sprite()
        coin.position = point
        coin.zPosition = 1
        let spin = SKAction.repeatForever(.sequence([
            .scaleX(to: 0.3, duration: 0.4), .scaleX(to: 1, duration: 0.4)
        ]))
        coin.run(.sequence([.wait(forDuration: Double.random(in: 0...0.8)), spin]))
        gameLayer.addChild(coin)
        coinNodes.append(coin)
    }

    // MARK: Collisions

    private func checkCollisions() {
        let size = Tuning.playerHitSize
        let feet = Tuning.groundY + height * playerScale
        let playerRect = CGRect(x: playerX - size.width / 2, y: feet + 3, width: size.width, height: size.height)
        for o in obstacles {
            let hit = o.kind.hitSize
            let rect = CGRect(x: o.node.position.x - hit.width / 2, y: Tuning.groundY, width: hit.width, height: hit.height)
            if playerRect.intersects(rect) {
                crash()
                return
            }
        }
        let center = CGPoint(x: playerX, y: feet + 22)
        var collected: [Int] = []
        for (i, coin) in coinNodes.enumerated()
        where hypot(coin.position.x - center.x, coin.position.y - center.y) < 34 {
            collected.append(i)
        }
        for i in collected.reversed() {
            let coin = coinNodes.remove(at: i)
            sparkleBurst(at: coin.position)
            coin.removeFromParent()
            coinCount += 1
            gameDelegate?.gameScene(didUpdateScore: score, coins: coinCount)
            gameDelegate?.gameSceneDidCollectCoin()
        }
    }

    private func crash() {
        mode = .over
        velocityY = 520
        grounded = false
        jumpBuffer = 0
        player.flashHit()
        player.run(.rotate(toAngle: -0.5, duration: 0.25))
        sparkleBurst(at: CGPoint(x: playerX, y: Tuning.groundY + 30 * playerScale), color: UIColor(hex: 0xFF8FA3))
        shake()
        gameDelegate?.gameSceneDidHit()
        let finalScore = score, finalCoins = coinCount
        run(.sequence([.wait(forDuration: 0.6), .run { [weak self] in
            self?.gameDelegate?.gameSceneDidFinish(score: finalScore, coins: finalCoins)
        }]), withKey: "finish")
    }

    // MARK: Effects

    private func shake() {
        let moves: [(CGFloat, CGFloat)] = [(6, 4), (-12, -8), (10, 6), (-4, -2)]
        let steps = moves.map { SKAction.moveBy(x: $0.0, y: $0.1, duration: 0.04) }
        world.run(.sequence(steps), withKey: "shake")
    }

    private func sparkleBurst(at point: CGPoint, color: UIColor? = nil) {
        let count = 7
        for i in 0..<count {
            let s = TextureFactory.sparkle.sprite()
            if let color { s.color = color; s.colorBlendFactor = 0.8 }
            s.position = point
            s.zPosition = 1
            s.setScale(CGFloat.random(in: 0.7...1.1))
            fxLayer.addChild(s)
            let angle = CGFloat(i) / CGFloat(count) * 2 * .pi + CGFloat.random(in: -0.3...0.3)
            let radius = CGFloat.random(in: 26...46)
            s.run(.sequence([
                .group([
                    .moveBy(x: cos(angle) * radius, y: sin(angle) * radius, duration: 0.45).easeOut(),
                    .rotate(byAngle: CGFloat.random(in: -2...2), duration: 0.45),
                    .sequence([.wait(forDuration: 0.2), .fadeOut(withDuration: 0.25)]),
                    .scale(to: 0.2, duration: 0.45)
                ]),
                .removeFromParent()
            ]))
        }
    }

    private func puff(at point: CGPoint, count: Int) {
        for _ in 0..<count {
            let p = TextureFactory.puff.sprite()
            p.position = CGPoint(x: point.x + CGFloat.random(in: -8...8), y: point.y + 2)
            p.setScale(0.35)
            p.alpha = 0.8
            fxLayer.addChild(p)
            p.run(.sequence([
                .group([
                    .moveBy(x: CGFloat.random(in: -22...(-6)), y: CGFloat.random(in: 6...16), duration: 0.35),
                    .scale(to: CGFloat.random(in: 0.7...1.0), duration: 0.35),
                    .fadeOut(withDuration: 0.35)
                ]),
                .removeFromParent()
            ]))
        }
    }

    /// Confetti shower for a new high score.
    func celebrate() {
        for _ in 0..<70 {
            let piece = SKSpriteNode(color: Palette.confetti.randomElement() ?? .white, size: CGSize(width: 8, height: 12))
            piece.position = CGPoint(x: CGFloat.random(in: 0...viewWidth),
                                     y: Tuning.worldHeight + CGFloat.random(in: 10...120))
            piece.zRotation = CGFloat.random(in: 0...(2 * .pi))
            piece.zPosition = 20
            fxLayer.addChild(piece)
            let fall = Double.random(in: 2.2...3.6)
            piece.run(.sequence([
                .wait(forDuration: Double.random(in: 0...0.8)),
                .group([
                    .moveBy(x: CGFloat.random(in: -70...70), y: -(Tuning.worldHeight + 160), duration: fall),
                    .rotate(byAngle: CGFloat.random(in: -9...9), duration: fall),
                    .sequence([.wait(forDuration: fall * 0.75), .fadeOut(withDuration: fall * 0.25)])
                ]),
                .removeFromParent()
            ]))
        }
    }
}

private extension SKAction {
    func easeOut() -> SKAction {
        timingMode = .easeOut
        return self
    }

    func easeInOut() -> SKAction {
        timingMode = .easeInEaseOut
        return self
    }
}
