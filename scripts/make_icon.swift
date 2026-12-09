// Draws the Kakemono app icon (a hanging scroll, 掛物, with one brush stroke
// and two 抹茶 風帯) and writes Resources/AppIcon.icns.
//
//   swift scripts/make_icon.swift
//
// Like Temae's and Chanoma's icons, the artwork is defined on a 120×120 tile
// and scaled onto the standard macOS 1024 canvas (824 px body, 100 px margin).
import AppKit
import CoreGraphics

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha)
}

let tilePaper = color(0xF3EEE4)
let tileEdge = color(0xD9CFBF)
let mounting = color(0xB89B78)    // 木肌
let mountingDark = color(0x9C8060)
let honshi = color(0xFAF7F0)      // 本紙
let ink = color(0x2E2B26)         // 墨
let matcha = color(0x8FA37A)      // 風帯
let roller = color(0x5A4632)
let cord = color(0x6E5A44)

func render(size: Int) -> Data {
    let ctx = CGContext(
        data: nil, width: size, height: size, bitsPerComponent: 8,
        bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let s = CGFloat(size) / 1024
    ctx.translateBy(x: 0, y: CGFloat(size))
    ctx.scaleBy(x: 1, y: -1)
    ctx.translateBy(x: 100 * s, y: 100 * s)
    let k = 824 * s / 120
    ctx.scaleBy(x: k, y: k)

    let tile = CGPath(
        roundedRect: CGRect(x: 0, y: 0, width: 120, height: 120),
        cornerWidth: 28, cornerHeight: 28, transform: nil)
    ctx.addPath(tile)
    ctx.setFillColor(tilePaper)
    ctx.fillPath()
    ctx.addPath(tile)
    ctx.setStrokeColor(tileEdge)
    ctx.setLineWidth(max(0.5, 1 / k))
    ctx.strokePath()

    // The hanging cord, a small triangle from the nail.
    ctx.setStrokeColor(cord)
    ctx.setLineWidth(1.4)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: 46, y: 22))
    ctx.addLine(to: CGPoint(x: 60, y: 11))
    ctx.addLine(to: CGPoint(x: 74, y: 22))
    ctx.strokePath()

    // Top rod.
    ctx.setFillColor(roller)
    ctx.fill(CGRect(x: 38, y: 21, width: 44, height: 3))

    // Mounting (表具) and the paper (本紙).
    ctx.setFillColor(mounting)
    ctx.fill(CGRect(x: 40, y: 24, width: 40, height: 76))
    ctx.setFillColor(mountingDark)
    ctx.fill(CGRect(x: 40, y: 24, width: 40, height: 14))  // 天
    ctx.fill(CGRect(x: 40, y: 90, width: 40, height: 10))  // 地
    ctx.setFillColor(honshi)
    ctx.fill(CGRect(x: 45, y: 38, width: 30, height: 52))

    // Two 風帯 hanging from the top, in 抹茶.
    ctx.setFillColor(matcha)
    ctx.fill(CGRect(x: 50, y: 24, width: 3.2, height: 21))
    ctx.fill(CGRect(x: 66.8, y: 24, width: 3.2, height: 21))

    // One brush stroke, thick at the top and trailing off.
    let stroke = CGMutablePath()
    stroke.move(to: CGPoint(x: 57.5, y: 49))
    stroke.addCurve(to: CGPoint(x: 63.5, y: 50), control1: CGPoint(x: 59.5, y: 47), control2: CGPoint(x: 62, y: 47.5))
    stroke.addCurve(to: CGPoint(x: 61.2, y: 83), control1: CGPoint(x: 63.5, y: 62), control2: CGPoint(x: 62.5, y: 74))
    stroke.addCurve(to: CGPoint(x: 59.6, y: 83), control1: CGPoint(x: 60.8, y: 84), control2: CGPoint(x: 60, y: 84))
    stroke.addCurve(to: CGPoint(x: 57.5, y: 49), control1: CGPoint(x: 58.8, y: 72), control2: CGPoint(x: 57.6, y: 60))
    stroke.closeSubpath()
    ctx.addPath(stroke)
    ctx.setFillColor(ink)
    ctx.fillPath()

    // Bottom roller (軸) with its knobs.
    ctx.setFillColor(roller)
    let axis = CGPath(roundedRect: CGRect(x: 36, y: 99, width: 48, height: 5),
                      cornerWidth: 2.5, cornerHeight: 2.5, transform: nil)
    ctx.addPath(axis)
    ctx.fillPath()

    let image = ctx.makeImage()!
    let rep = NSBitmapImageRep(cgImage: image)
    return rep.representation(using: .png, properties: [:])!
}

let fm = FileManager.default
let iconset = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("AppIcon.iconset")
try? fm.removeItem(at: iconset)
try! fm.createDirectory(at: iconset, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try! render(size: base).write(to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
    try! render(size: base * 2).write(to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}
try! fm.createDirectory(atPath: "Resources", withIntermediateDirectories: true)
try! render(size: 1024).write(to: URL(fileURLWithPath: "Resources/AppIcon.png"))
let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
task.arguments = ["-c", "icns", iconset.path, "-o", "Resources/AppIcon.icns"]
try! task.run()
task.waitUntilExit()
print(task.terminationStatus == 0 ? "Resources/AppIcon.icns" : "iconutil failed")
