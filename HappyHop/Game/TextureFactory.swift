import SpriteKit
import UIKit

/// A rendered texture plus the size (in logical points) it should be displayed at.
struct Art {
    let texture: SKTexture
    let size: CGSize

    @MainActor
    func sprite() -> SKSpriteNode {
        SKSpriteNode(texture: texture, size: size)
    }
}

/// Draws every visual asset in code with CoreGraphics. Each asset is rendered once and cached.
@MainActor
enum TextureFactory {
    // MARK: Helpers

    private static func render(_ size: CGSize, _ draw: (CGContext) -> Void) -> Art {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 3
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: size, format: format).image { draw($0.cgContext) }
        let texture = SKTexture(image: image)
        texture.filteringMode = .linear
        return Art(texture: texture, size: size)
    }

    private static func fillGradient(_ ctx: CGContext, _ colors: [UIColor], from: CGPoint, to: CGPoint) {
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                  colors: colors.map(\.cgColor) as CFArray, locations: nil)!
        ctx.drawLinearGradient(gradient, start: from, end: to,
                               options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    private static func fillRadial(_ ctx: CGContext, center: CGPoint, radius: CGFloat, inner: UIColor, outer: UIColor) {
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                  colors: [inner.cgColor, outer.cgColor] as CFArray, locations: nil)!
        ctx.drawRadialGradient(gradient, startCenter: center, startRadius: 0,
                               endCenter: center, endRadius: radius, options: [])
    }

    private static func oval(_ rect: CGRect, _ color: UIColor) {
        color.setFill()
        UIBezierPath(ovalIn: rect).fill()
    }

    // MARK: Character

    static let bunnyBody = render(CGSize(width: 68, height: 60)) { ctx in
        oval(CGRect(x: 0, y: 34, width: 16, height: 16), .white) // tail
        let body = UIBezierPath(ovalIn: CGRect(x: 6, y: 4, width: 58, height: 54))
        ctx.saveGState()
        body.addClip()
        fillGradient(ctx, [UIColor(hex: 0xFFC9D4), UIColor(hex: 0xFF9DB3)],
                     from: CGPoint(x: 0, y: 4), to: CGPoint(x: 0, y: 58))
        ctx.restoreGState()
        oval(CGRect(x: 20, y: 30, width: 38, height: 26), UIColor(hex: 0xFFF4EC)) // belly
        // eyes
        for x in [37.0, 51.0] as [CGFloat] {
            oval(CGRect(x: x, y: 18, width: 7, height: 10), Palette.ink)
            oval(CGRect(x: x + 1.6, y: 19.5, width: 2.8, height: 2.8), .white)
        }
        // cheeks
        oval(CGRect(x: 31, y: 30, width: 9, height: 6), UIColor(hex: 0xFF7F9C, alpha: 0.55))
        oval(CGRect(x: 53, y: 30, width: 9, height: 6), UIColor(hex: 0xFF7F9C, alpha: 0.55))
        // nose and smile
        oval(CGRect(x: 44, y: 28, width: 5, height: 3.5), UIColor(hex: 0xE5607F))
        let smile = UIBezierPath(arcCenter: CGPoint(x: 46.5, y: 31), radius: 3.2,
                                 startAngle: .pi * 0.15, endAngle: .pi * 0.85, clockwise: true)
        smile.lineWidth = 1.2
        smile.lineCapStyle = .round
        Palette.ink.setStroke()
        smile.stroke()
    }

    static let bunnyEar = render(CGSize(width: 16, height: 36)) { _ in
        let outer = UIBezierPath(roundedRect: CGRect(x: 1, y: 1, width: 14, height: 34), cornerRadius: 7)
        UIColor(hex: 0xFFB0C2).setFill()
        outer.fill()
        UIColor(hex: 0xFFE3EA).setFill()
        UIBezierPath(roundedRect: CGRect(x: 4.5, y: 6, width: 7, height: 24), cornerRadius: 3.5).fill()
    }

    static let bunnyFoot = render(CGSize(width: 18, height: 10)) { _ in
        oval(CGRect(x: 0, y: 0, width: 18, height: 10), UIColor(hex: 0xFF93AB))
        oval(CGRect(x: 8, y: 2, width: 8, height: 4), UIColor(hex: 0xFFB6C6))
    }

    // MARK: Obstacles and coins

    static let rock = render(ObstacleKind.rock.size) { ctx in
        let body = UIBezierPath(roundedRect: CGRect(x: 1, y: 6, width: 46, height: 30), cornerRadius: 15)
        ctx.saveGState()
        body.addClip()
        fillGradient(ctx, [UIColor(hex: 0xD3D0E6), UIColor(hex: 0xA9A5C4)],
                     from: CGPoint(x: 0, y: 6), to: CGPoint(x: 0, y: 36))
        ctx.restoreGState()
        UIColor(hex: 0xC2BFD9).setFill()
        UIBezierPath(roundedRect: CGRect(x: 10, y: 1, width: 26, height: 20), cornerRadius: 10).fill()
        UIColor(hex: 0xE9E7F5, alpha: 0.8).setFill()
        UIBezierPath(ovalIn: CGRect(x: 14, y: 6, width: 10, height: 5)).fill()
        UIColor(hex: 0x8F8BAE, alpha: 0.5).setStroke()
        let crack = UIBezierPath()
        crack.move(to: CGPoint(x: 30, y: 16))
        crack.addLine(to: CGPoint(x: 27, y: 22))
        crack.addLine(to: CGPoint(x: 31, y: 27))
        crack.lineWidth = 1.5
        crack.lineCapStyle = .round
        crack.stroke()
    }

    static let mushroom = render(ObstacleKind.mushroom.size) { ctx in
        UIColor(hex: 0xFFF3E1).setFill()
        UIBezierPath(roundedRect: CGRect(x: 15, y: 22, width: 14, height: 22), cornerRadius: 6).fill()
        let cap = UIBezierPath(ovalIn: CGRect(x: 1, y: 2, width: 42, height: 36))
        ctx.saveGState()
        ctx.clip(to: CGRect(x: 0, y: 0, width: 44, height: 27))
        cap.addClip()
        fillGradient(ctx, [UIColor(hex: 0xFF9AA8), UIColor(hex: 0xF2627F)],
                     from: CGPoint(x: 0, y: 2), to: CGPoint(x: 0, y: 27))
        ctx.restoreGState()
        let dots: [(CGFloat, CGFloat, CGFloat)] = [(9, 12, 8), (25, 7, 9), (32, 17, 6), (17, 18, 5)]
        for (x, y, d) in dots {
            oval(CGRect(x: x, y: y, width: d, height: d), UIColor(white: 1, alpha: 0.92))
        }
    }

    static let box = render(ObstacleKind.box.size) { ctx in
        let rect = CGRect(x: 1.5, y: 1.5, width: 39, height: 39)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: 7)
        ctx.saveGState()
        path.addClip()
        fillGradient(ctx, [UIColor(hex: 0xF3C98C), UIColor(hex: 0xE2A967)],
                     from: CGPoint(x: 0, y: 1), to: CGPoint(x: 0, y: 41))
        ctx.restoreGState()
        UIColor(hex: 0xB77C45).setStroke()
        path.lineWidth = 3
        path.stroke()
        let planks = UIBezierPath()
        planks.move(to: CGPoint(x: 5, y: 14)); planks.addLine(to: CGPoint(x: 37, y: 14))
        planks.move(to: CGPoint(x: 5, y: 28)); planks.addLine(to: CGPoint(x: 37, y: 28))
        planks.move(to: CGPoint(x: 8, y: 8)); planks.addLine(to: CGPoint(x: 34, y: 34))
        planks.lineWidth = 2.2
        planks.lineCapStyle = .round
        UIColor(hex: 0xC48A50).setStroke()
        planks.stroke()
    }

    static let coin = render(CGSize(width: 32, height: 32)) { ctx in
        fillRadial(ctx, center: CGPoint(x: 16, y: 16), radius: 16,
                   inner: UIColor(hex: 0xFFE680, alpha: 0.55), outer: UIColor(hex: 0xFFE680, alpha: 0))
        oval(CGRect(x: 4, y: 4, width: 24, height: 24), Palette.goldDark)
        oval(CGRect(x: 5, y: 5, width: 22, height: 22), Palette.gold)
        UIColor(hex: 0xF7B92E).setStroke()
        let ring = UIBezierPath(ovalIn: CGRect(x: 9, y: 9, width: 14, height: 14))
        ring.lineWidth = 1.8
        ring.stroke()
        oval(CGRect(x: 9, y: 8, width: 6, height: 4), UIColor(white: 1, alpha: 0.75))
    }

    // MARK: Particles and effects

    static let sparkle = render(CGSize(width: 16, height: 16)) { _ in
        let star = UIBezierPath()
        let c = CGPoint(x: 8, y: 8)
        for i in 0..<8 {
            let r: CGFloat = i % 2 == 0 ? 8 : 2.6
            let a = CGFloat(i) * .pi / 4 - .pi / 2
            let p = CGPoint(x: c.x + cos(a) * r, y: c.y + sin(a) * r)
            if i == 0 { star.move(to: p) } else { star.addLine(to: p) }
        }
        star.close()
        UIColor(hex: 0xFFE27A).setFill()
        star.fill()
    }

    static let puff = render(CGSize(width: 16, height: 16)) { _ in
        oval(CGRect(x: 0, y: 0, width: 16, height: 16), UIColor(white: 1, alpha: 0.85))
    }

    static let shadow = render(CGSize(width: 44, height: 10)) { _ in
        oval(CGRect(x: 0, y: 0, width: 44, height: 10), UIColor(hex: 0x2F5D3A, alpha: 0.22))
    }

    // MARK: Backdrop

    static let sky = render(CGSize(width: 8, height: 400)) { ctx in
        fillGradient(ctx, [Palette.skyTop, Palette.skyBottom, UIColor(hex: 0xFFF3E4)],
                     from: .zero, to: CGPoint(x: 0, y: 400))
    }

    static let sun = render(CGSize(width: 150, height: 150)) { ctx in
        fillRadial(ctx, center: CGPoint(x: 75, y: 75), radius: 75,
                   inner: UIColor(hex: 0xFFF3B0, alpha: 0.8), outer: UIColor(hex: 0xFFF3B0, alpha: 0))
        oval(CGRect(x: 45, y: 45, width: 60, height: 60), UIColor(hex: 0xFFF1A6))
    }

    static let clouds: [Art] = [
        cloud(width: 150, puffs: [(0, 20, 60, 36), (35, 0, 62, 50), (80, 12, 64, 40), (50, 20, 70, 30)]),
        cloud(width: 110, puffs: [(0, 14, 44, 30), (24, 0, 50, 42), (60, 10, 48, 32)]),
        cloud(width: 130, puffs: [(0, 18, 50, 30), (30, 2, 54, 44), (70, 14, 58, 34), (45, 22, 60, 24)])
    ]

    private static func cloud(width: CGFloat, puffs: [(CGFloat, CGFloat, CGFloat, CGFloat)]) -> Art {
        render(CGSize(width: width, height: 54)) { _ in
            for p in puffs {
                oval(CGRect(x: p.0, y: p.1, width: p.2, height: p.3), UIColor(white: 1, alpha: 0.92))
            }
        }
    }

    /// Seamless 1024 pt wide hills. All sine frequencies are whole numbers, so the edges match.
    private static func hills(base: CGFloat, amp1: CGFloat, amp2: CGFloat, k1: Double, k2: Double,
                              phase: Double, top: UIColor, bottom: UIColor,
                              decorations: [(CGFloat, Bool)] = []) -> Art {
        let w: CGFloat = 1024, h: CGFloat = 220
        func height(at x: CGFloat) -> CGFloat {
            let t = Double(x / w) * 2 * .pi
            return base + amp1 * CGFloat(sin(t * k1 + phase)) + amp2 * CGFloat(sin(t * k2 + phase * 2.3))
        }
        return render(CGSize(width: w, height: h)) { ctx in
            let path = UIBezierPath()
            path.move(to: CGPoint(x: 0, y: h))
            var x: CGFloat = 0
            while x <= w {
                path.addLine(to: CGPoint(x: x, y: h - height(at: x)))
                x += 4
            }
            path.addLine(to: CGPoint(x: w, y: h))
            path.close()
            ctx.saveGState()
            path.addClip()
            fillGradient(ctx, [top, bottom], from: CGPoint(x: 0, y: h - base - amp1 - amp2), to: CGPoint(x: 0, y: h))
            ctx.restoreGState()
            for (dx, isTree) in decorations {
                let y = h - height(at: dx)
                if isTree {
                    UIColor(hex: 0xC99B73).setFill()
                    UIBezierPath(roundedRect: CGRect(x: dx - 3, y: y - 20, width: 6, height: 24), cornerRadius: 3).fill()
                    oval(CGRect(x: dx - 16, y: y - 50, width: 32, height: 34), UIColor(hex: 0x86D08F))
                    oval(CGRect(x: dx - 11, y: y - 46, width: 12, height: 9), UIColor(hex: 0xB1E8B3, alpha: 0.7))
                } else {
                    oval(CGRect(x: dx - 14, y: y - 16, width: 28, height: 22), UIColor(hex: 0x86D08F))
                    oval(CGRect(x: dx - 4, y: y - 22, width: 20, height: 18), UIColor(hex: 0x9BDDA0))
                }
            }
        }
    }

    static let farHills = hills(base: 118, amp1: 30, amp2: 12, k1: 2, k2: 5, phase: 0.6,
                                top: UIColor(hex: 0xBFE2EC), bottom: UIColor(hex: 0xD3EEF0))
    static let midHills = hills(base: 84, amp1: 26, amp2: 9, k1: 3, k2: 7, phase: 2.1,
                                top: UIColor(hex: 0xAEE3C4), bottom: UIColor(hex: 0xC4EFD2),
                                decorations: [(150, false), (520, false), (830, false)])
    static let nearHills = hills(base: 54, amp1: 16, amp2: 7, k1: 4, k2: 9, phase: 4.0,
                                 top: UIColor(hex: 0x9ADFA6), bottom: UIColor(hex: 0xB0EAB5),
                                 decorations: [(90, true), (330, false), (610, true), (700, true), (940, false)])

    static let ground = render(CGSize(width: 512, height: 110)) { ctx in
        UIColor(hex: 0xF0D4AC).setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 512, height: 110))
        // soil speckles
        let speckles: [(CGFloat, CGFloat, CGFloat)] = [(40, 50, 3), (130, 74, 4), (220, 44, 2.5), (300, 86, 3.5),
                                                       (390, 56, 3), (460, 80, 4), (90, 96, 2.5), (350, 36, 2.5)]
        for (x, y, r) in speckles {
            oval(CGRect(x: x, y: y, width: r * 2, height: r), UIColor(hex: 0xDDB98A))
        }
        // grass band with scalloped lower edge (period divides 512)
        let grass = UIBezierPath()
        grass.move(to: .zero)
        grass.addLine(to: CGPoint(x: 512, y: 0))
        var x: CGFloat = 512
        while x >= 0 {
            grass.addLine(to: CGPoint(x: x, y: 18 + 5 * CGFloat(sin(Double(x) / 512 * 2 * .pi * 16))))
            x -= 4
        }
        grass.close()
        ctx.saveGState()
        grass.addClip()
        fillGradient(ctx, [UIColor(hex: 0x93E39B), UIColor(hex: 0x73CB85)],
                     from: .zero, to: CGPoint(x: 0, y: 24))
        ctx.restoreGState()
        // little flowers
        let flowers: [(CGFloat, UInt32)] = [(60, 0xFFFFFF), (210, 0xFFD3E0), (350, 0xFFFFFF), (470, 0xFFE9A8)]
        for (x, c) in flowers {
            oval(CGRect(x: x, y: 6, width: 6, height: 6), UIColor(hex: c))
        }
    }
}

extension ObstacleKind {
    @MainActor
    var art: Art {
        switch self {
        case .rock: return TextureFactory.rock
        case .mushroom: return TextureFactory.mushroom
        case .box: return TextureFactory.box
        }
    }
}
