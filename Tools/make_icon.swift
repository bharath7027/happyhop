// Generates the 1024x1024 app icon. Run: swift Tools/make_icon.swift
import AppKit

let size = 1024
let space = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                          space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { exit(1) }

func color(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}
func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: CGColor) {
    ctx.setFillColor(c); ctx.fillEllipse(in: CGRect(x: x, y: y, width: w, height: h))
}
func pill(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: CGColor) {
    ctx.setFillColor(c)
    ctx.addPath(CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: w / 2, cornerHeight: w / 2, transform: nil))
    ctx.fillPath()
}

// Sky (CoreGraphics origin is bottom-left)
let sky = CGGradient(colorsSpace: space, colors: [color(0xE6F5FF), color(0x7CC4FA)] as CFArray, locations: nil)!
ctx.drawLinearGradient(sky, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: size), options: [])
oval(700, 700, 200, 200, color(0xFFF1A6))
oval(120, 760, 260, 110, color(0xFFFFFF, 0.9))
oval(220, 820, 200, 120, color(0xFFFFFF, 0.9))
// Hills
oval(-300, -520, 1100, 900, color(0xAEE3C4))
oval(300, -600, 1200, 900, color(0x9ADFA6))
ctx.setFillColor(color(0x7FD18B)); ctx.fill(CGRect(x: 0, y: 0, width: size, height: 150))
// Bunny
pill(380, 520, 90, 300, color(0xFFB0C2)); pill(410, 560, 30, 220, color(0xFFE3EA))
pill(560, 520, 90, 300, color(0xFFB0C2)); pill(590, 560, 30, 220, color(0xFFE3EA))
oval(250, 200, 520, 460, color(0xFFB3C6))
oval(330, 200, 360, 250, color(0xFFF4EC))
oval(380, 420, 70, 110, color(0x4A3B5C)); oval(400, 480, 26, 26, color(0xFFFFFF))
oval(580, 420, 70, 110, color(0x4A3B5C)); oval(600, 480, 26, 26, color(0xFFFFFF))
oval(300, 350, 90, 55, color(0xFF7F9C, 0.55)); oval(640, 350, 90, 55, color(0xFF7F9C, 0.55))
oval(470, 365, 90, 60, color(0xE5607F))
oval(440, 175, 170, 70, color(0xFF93AB))

guard let image = ctx.makeImage() else { exit(1) }
let rep = NSBitmapImageRep(cgImage: image)
let data = rep.representation(using: .png, properties: [:])!
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1]
    : "HappyHop/Resources/Assets.xcassets/AppIcon.appiconset/icon.png"
try data.write(to: URL(fileURLWithPath: out))
print("Wrote \(out)")
