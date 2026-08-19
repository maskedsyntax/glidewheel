// Generates assets/AppIcon.icns — a minimal mouse body with a scroll wheel and
// up/down arrows. Run: swift scripts/make-icon.swift
import AppKit

func drawIcon(size: CGFloat, into context: CGContext) {
    let s = size
    let rect = CGRect(x: 0, y: 0, width: s, height: s)

    // Rounded-rect background with a soft vertical gradient.
    let inset = s * 0.06
    let bg = CGPath(roundedRect: rect.insetBy(dx: inset, dy: inset),
                    cornerWidth: s * 0.22, cornerHeight: s * 0.22, transform: nil)
    context.saveGState()
    context.addPath(bg)
    context.clip()
    let colors = [
        CGColor(red: 0.20, green: 0.44, blue: 0.98, alpha: 1),
        CGColor(red: 0.12, green: 0.25, blue: 0.72, alpha: 1),
    ] as CFArray
    let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1])!
    context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: s), end: CGPoint(x: 0, y: 0), options: [])
    context.restoreGState()

    // Mouse body: a capsule outline.
    let bodyW = s * 0.30
    let bodyH = s * 0.44
    let body = CGRect(x: (s - bodyW) / 2, y: (s - bodyH) / 2, width: bodyW, height: bodyH)
    let bodyPath = CGPath(roundedRect: body, cornerWidth: bodyW / 2, cornerHeight: bodyW / 2, transform: nil)
    context.setStrokeColor(CGColor(gray: 1, alpha: 1))
    context.setLineWidth(s * 0.045)
    context.setLineCap(.round)
    context.addPath(bodyPath)
    context.strokePath()

    // Scroll wheel.
    let wheelH = s * 0.09
    context.move(to: CGPoint(x: s / 2, y: body.maxY - s * 0.075))
    context.addLine(to: CGPoint(x: s / 2, y: body.maxY - s * 0.075 - wheelH))
    context.strokePath()

    // Up and down arrows flanking the body — the "independent direction" idea.
    func arrow(atX x: CGFloat, pointingUp: Bool) {
        let w = s * 0.085
        let h = s * 0.075
        let midY = s / 2
        let tipY = pointingUp ? midY + h : midY - h
        let baseY = pointingUp ? midY - h : midY + h
        context.move(to: CGPoint(x: x - w / 2, y: baseY + (pointingUp ? h : -h)))
        context.addLine(to: CGPoint(x: x, y: tipY))
        context.addLine(to: CGPoint(x: x + w / 2, y: baseY + (pointingUp ? h : -h)))
        context.strokePath()
        context.move(to: CGPoint(x: x, y: tipY))
        context.addLine(to: CGPoint(x: x, y: baseY))
        context.strokePath()
    }
    arrow(atX: s * 0.26, pointingUp: true)
    arrow(atX: s * 0.74, pointingUp: false)
}

func makePNG(size: Int) -> Data {
    let context = CGContext(
        data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    drawIcon(size: CGFloat(size), into: context)
    let image = context.makeImage()!
    let rep = NSBitmapImageRep(cgImage: image)
    return rep.representation(using: .png, properties: [:])!
}

let fm = FileManager.default
let iconset = URL(fileURLWithPath: "assets/AppIcon.iconset")
try? fm.removeItem(at: iconset)
try fm.createDirectory(at: iconset, withIntermediateDirectories: true)

for (base, scale) in [(16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2), (256, 1), (256, 2), (512, 1), (512, 2)] {
    let name = scale == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
    try makePNG(size: base * scale).write(to: iconset.appendingPathComponent(name))
}

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", "assets/AppIcon.icns"]
try iconutil.run()
iconutil.waitUntilExit()
try? fm.removeItem(at: iconset)
print(iconutil.terminationStatus == 0 ? "assets/AppIcon.icns written" : "iconutil failed")
