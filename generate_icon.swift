import Cocoa

func generateIcon(size: Int) -> NSImage {
    let s = CGFloat(size)
    let img = NSImage(size: NSSize(width: s, height: s))
    img.lockFocus()

    let ctx = NSGraphicsContext.current!.cgContext

    // Background - rounded square
    let bgRect = CGRect(x: s * 0.05, y: s * 0.05, width: s * 0.9, height: s * 0.9)
    let bgPath = CGPath(roundedRect: bgRect, cornerWidth: s * 0.18, cornerHeight: s * 0.18, transform: nil)

    // Mustard yellow background
    ctx.setFillColor(CGColor(red: 0.89, green: 0.72, blue: 0.15, alpha: 1.0))
    ctx.addPath(bgPath)
    ctx.fillPath()

    // Subtle darker border
    ctx.setStrokeColor(CGColor(red: 0.75, green: 0.58, blue: 0.08, alpha: 1.0))
    ctx.setLineWidth(s * 0.015)
    ctx.addPath(bgPath)
    ctx.strokePath()

    // Notepad page - white with slight shadow
    let pageX = s * 0.2
    let pageY = s * 0.12
    let pageW = s * 0.6
    let pageH = s * 0.72
    let pageRect = CGRect(x: pageX, y: pageY, width: pageW, height: pageH)

    // Page shadow
    ctx.setShadow(offset: CGSize(width: s * 0.01, height: -s * 0.015), blur: s * 0.03, color: CGColor(red: 0, green: 0, blue: 0, alpha: 0.3))
    let pagePath = CGPath(roundedRect: pageRect, cornerWidth: s * 0.03, cornerHeight: s * 0.03, transform: nil)
    ctx.setFillColor(CGColor(red: 0.98, green: 0.97, blue: 0.93, alpha: 1.0))
    ctx.addPath(pagePath)
    ctx.fillPath()

    // Reset shadow
    ctx.setShadow(offset: .zero, blur: 0)

    // Page top fold / header area
    let headerRect = CGRect(x: pageX, y: pageY + pageH - s * 0.1, width: pageW, height: s * 0.1)
    let headerPath = CGMutablePath()
    headerPath.addRoundedRect(in: CGRect(x: pageX, y: pageY + pageH - s * 0.1, width: pageW, height: s * 0.1), cornerWidth: s * 0.03, cornerHeight: s * 0.03)
    ctx.setFillColor(CGColor(red: 0.82, green: 0.65, blue: 0.1, alpha: 1.0))
    ctx.addPath(headerPath)
    ctx.fillPath()

    // Spiral binding dots at top
    let dotCount = 5
    let dotRadius = s * 0.015
    let dotY = pageY + pageH - s * 0.05
    for i in 0..<dotCount {
        let dotX = pageX + s * 0.08 + CGFloat(i) * (pageW - s * 0.16) / CGFloat(dotCount - 1)
        let dotRect = CGRect(x: dotX - dotRadius, y: dotY - dotRadius, width: dotRadius * 2, height: dotRadius * 2)
        ctx.setFillColor(CGColor(red: 0.65, green: 0.5, blue: 0.05, alpha: 1.0))
        ctx.fillEllipse(in: dotRect)
    }

    // Text lines
    let lineColor = CGColor(red: 0.7, green: 0.65, blue: 0.55, alpha: 0.6)
    ctx.setStrokeColor(lineColor)
    ctx.setLineWidth(s * 0.008)

    let lineStartX = pageX + s * 0.06
    let lineEndX = pageX + pageW - s * 0.06
    let firstLineY = pageY + pageH - s * 0.18
    let lineSpacing = s * 0.065

    for i in 0..<8 {
        let y = firstLineY - CGFloat(i) * lineSpacing
        if y < pageY + s * 0.04 { break }
        ctx.move(to: CGPoint(x: lineStartX, y: y))
        ctx.addLine(to: CGPoint(x: lineEndX, y: y))
        ctx.strokePath()
    }

    // "Written" text scribbles on some lines
    ctx.setStrokeColor(CGColor(red: 0.25, green: 0.22, blue: 0.18, alpha: 0.7))
    ctx.setLineWidth(s * 0.012)
    ctx.setLineCap(.round)

    // Line 1 - long scribble
    let scribbleY1 = firstLineY + s * 0.02
    ctx.move(to: CGPoint(x: lineStartX, y: scribbleY1))
    ctx.addLine(to: CGPoint(x: lineEndX - s * 0.08, y: scribbleY1))
    ctx.strokePath()

    // Line 2 - medium
    let scribbleY2 = firstLineY - lineSpacing + s * 0.02
    ctx.move(to: CGPoint(x: lineStartX, y: scribbleY2))
    ctx.addLine(to: CGPoint(x: lineStartX + pageW * 0.55, y: scribbleY2))
    ctx.strokePath()

    // Line 3 - long
    let scribbleY3 = firstLineY - lineSpacing * 2 + s * 0.02
    ctx.move(to: CGPoint(x: lineStartX, y: scribbleY3))
    ctx.addLine(to: CGPoint(x: lineEndX - s * 0.15, y: scribbleY3))
    ctx.strokePath()

    // Line 4 - short
    let scribbleY4 = firstLineY - lineSpacing * 3 + s * 0.02
    ctx.move(to: CGPoint(x: lineStartX, y: scribbleY4))
    ctx.addLine(to: CGPoint(x: lineStartX + pageW * 0.35, y: scribbleY4))
    ctx.strokePath()

    // Pencil in bottom right
    let pencilLen = s * 0.28
    let pencilW = s * 0.04
    let pencilStartX = s * 0.58
    let pencilStartY = s * 0.13
    let angle: CGFloat = 0.75 // radians

    ctx.saveGState()
    ctx.translateBy(x: pencilStartX, y: pencilStartY)
    ctx.rotate(by: angle)

    // Pencil body
    ctx.setFillColor(CGColor(red: 0.85, green: 0.65, blue: 0.1, alpha: 1.0))
    ctx.fill(CGRect(x: 0, y: -pencilW/2, width: pencilLen * 0.75, height: pencilW))

    // Pencil tip
    let tipPath = CGMutablePath()
    tipPath.move(to: CGPoint(x: -pencilLen * 0.08, y: 0))
    tipPath.addLine(to: CGPoint(x: 0, y: -pencilW/2))
    tipPath.addLine(to: CGPoint(x: 0, y: pencilW/2))
    tipPath.closeSubpath()
    ctx.setFillColor(CGColor(red: 0.3, green: 0.25, blue: 0.15, alpha: 1.0))
    ctx.addPath(tipPath)
    ctx.fillPath()

    // Pencil eraser
    ctx.setFillColor(CGColor(red: 0.9, green: 0.5, blue: 0.4, alpha: 1.0))
    ctx.fill(CGRect(x: pencilLen * 0.75, y: -pencilW/2, width: pencilLen * 0.12, height: pencilW))

    // Pencil metal band
    ctx.setFillColor(CGColor(red: 0.75, green: 0.75, blue: 0.72, alpha: 1.0))
    ctx.fill(CGRect(x: pencilLen * 0.72, y: -pencilW/2, width: pencilLen * 0.04, height: pencilW))

    ctx.restoreGState()

    img.unlockFocus()
    return img
}

// Generate iconset
let iconsetPath = "/Users/marek/developer/16_poznblok/PoznBlok.iconset"
let fm = FileManager.default
try? fm.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

let sizes: [(String, Int)] = [
    ("icon_16x16", 16),
    ("icon_16x16@2x", 32),
    ("icon_32x32", 32),
    ("icon_32x32@2x", 64),
    ("icon_128x128", 128),
    ("icon_128x128@2x", 256),
    ("icon_256x256", 256),
    ("icon_256x256@2x", 512),
    ("icon_512x512", 512),
    ("icon_512x512@2x", 1024),
]

for (name, size) in sizes {
    let img = generateIcon(size: size)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: size,
        pixelsHigh: size,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    img.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
    NSGraphicsContext.restoreGraphicsState()

    let data = rep.representation(using: .png, properties: [:])!
    let filePath = "\(iconsetPath)/\(name).png"
    try! data.write(to: URL(fileURLWithPath: filePath))
}

print("Iconset vygenerovany.")
