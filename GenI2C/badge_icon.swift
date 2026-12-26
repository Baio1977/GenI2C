import Cocoa

guard CommandLine.arguments.count >= 3 else { exit(1) }
let icnsPath = CommandLine.arguments[1]
let version = CommandLine.arguments[2]
let labelText = "V\(version)"

guard let baseIcon = NSImage(contentsOfFile: icnsPath) else { exit(1) }

let sizes = [16, 32, 64, 128, 256, 512, 1024]
let iconsetURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("GenI2CBadged.iconset")
try? FileManager.default.removeItem(at: iconsetURL)
try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

for px in sizes {
    let s = CGFloat(px)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!
    rep.size = NSSize(width: s, height: s)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    baseIcon.draw(in: NSRect(x: 0, y: 0, width: s, height: s), from: .zero, operation: .sourceOver, fraction: 1.0)

    if px >= 32 {
        let font = NSFont.systemFont(ofSize: s * 0.22, weight: .heavy)
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.white]
        let attrStr = NSAttributedString(string: labelText, attributes: attrs)
        let textSize = attrStr.size()
        let padX = s * 0.065
        let padY = s * 0.028
        let badgeW = textSize.width + padX * 2
        let badgeH = textSize.height + padY * 2
        let margin = s * 0.04
        let badgeRect = NSRect(x: s - badgeW - margin, y: margin, width: badgeW, height: badgeH)

        let path = NSBezierPath(roundedRect: badgeRect, xRadius: badgeH / 2.2, yRadius: badgeH / 2.2)
        NSColor(calibratedRed: 0.90, green: 0.10, blue: 0.12, alpha: 1.0).setFill()
        path.fill()
        NSColor.white.setStroke()
        path.lineWidth = max(1.0, s * 0.014)
        path.stroke()

        let textRect = NSRect(
            x: badgeRect.origin.x + (badgeRect.width - textSize.width) / 2,
            y: badgeRect.origin.y + (badgeRect.height - textSize.height) / 2,
            width: textSize.width,
            height: textSize.height
        )
        attrStr.draw(in: textRect)
    }
    NSGraphicsContext.restoreGraphicsState()

    let pngData = rep.representation(using: .png, properties: [:])!
    let filename: String
    switch px {
    case 16:   filename = "icon_16x16.png"
    case 32:   filename = "icon_16x16@2x.png"
    case 64:   filename = "icon_32x32@2x.png"
    case 128:  filename = "icon_128x128.png"
    case 256:  filename = "icon_128x128@2x.png"
    case 512:  filename = "icon_256x256@2x.png"
    case 1024: filename = "icon_512x512@2x.png"
    default:   filename = "icon_\(px)x\(px).png"
    }
    try pngData.write(to: iconsetURL.appendingPathComponent(filename))
    if px == 32 { try pngData.write(to: iconsetURL.appendingPathComponent("icon_32x32.png")) }
    if px == 256 { try pngData.write(to: iconsetURL.appendingPathComponent("icon_256x256.png")) }
    if px == 512 { try pngData.write(to: iconsetURL.appendingPathComponent("icon_512x512.png")) }
}

let task = Process()
task.launchPath = "/usr/bin/iconutil"
task.arguments = ["-c", "icns", iconsetURL.path, "-o", icnsPath]
task.launch()
task.waitUntilExit()
