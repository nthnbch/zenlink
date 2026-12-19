#!/usr/bin/env swift
// Renders the app icon into Resources/AppIcon.icns.
// Usage: swift scripts/make-icon.swift
import AppKit

func render(size: Int) -> Data {
    let s = CGFloat(size)
    let image = NSImage(size: NSSize(width: s, height: s), flipped: false) { rect in
        // macOS icon grid: the squircle fills 80% of the canvas.
        let body = rect.insetBy(dx: s * 0.1, dy: s * 0.1)
        let path = NSBezierPath(roundedRect: body, xRadius: body.width * 0.225, yRadius: body.width * 0.225)

        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.25)
        shadow.shadowOffset = NSSize(width: 0, height: -s * 0.012)
        shadow.shadowBlurRadius = s * 0.025
        shadow.set()
        NSColor.black.setFill()
        path.fill()
        NSGraphicsContext.restoreGraphicsState()

        // Dominium palette: near-black body, a hairline so it stays visible on
        // dark wallpapers, white glyph. No hue, no gradient.
        NSColor(srgbRed: 0x0D / 255, green: 0x0D / 255, blue: 0x0D / 255, alpha: 1).setFill()
        path.fill()
        NSColor(srgbRed: 0x2E / 255, green: 0x2E / 255, blue: 0x2E / 255, alpha: 1).setStroke()
        path.lineWidth = max(1, s * 0.006)
        path.stroke()

        let config = NSImage.SymbolConfiguration(pointSize: s * 0.42, weight: .semibold)
            .applying(.init(paletteColors: [.white]))
        if let symbol = NSImage(systemSymbolName: "link", accessibilityDescription: nil)?
            .withSymbolConfiguration(config) {
            let glyph = symbol.size
            symbol.draw(in: NSRect(x: (s - glyph.width) / 2, y: (s - glyph.height) / 2,
                                   width: glyph.width, height: glyph.height))
        }
        return true
    }
    let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
    return rep.representation(using: .png, properties: [:])!
}

let fm = FileManager.default
let root = URL(fileURLWithPath: fm.currentDirectoryPath)
let iconset = fm.temporaryDirectory.appendingPathComponent("AppIcon.iconset")
try? fm.removeItem(at: iconset)
try fm.createDirectory(at: iconset, withIntermediateDirectories: true)

for base in [16, 32, 128, 256, 512] {
    try render(size: base).write(to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
    try render(size: base * 2).write(to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}

let out = root.appendingPathComponent("Resources/AppIcon.icns")
let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
task.arguments = ["-c", "icns", iconset.path, "-o", out.path]
try task.run()
task.waitUntilExit()
try? fm.removeItem(at: iconset)
print(task.terminationStatus == 0 ? "Wrote \(out.path)" : "iconutil failed")
