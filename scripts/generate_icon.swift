#!/usr/bin/env swift
import AppKit

let outputPath = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : "icon_1024.png"

let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size)
image.lockFocus()

let cornerRadius: CGFloat = 224
let bgRect = NSRect(origin: .zero, size: size)
let bgPath = NSBezierPath(roundedRect: bgRect, xRadius: cornerRadius, yRadius: cornerRadius)
bgPath.addClip()

let gradient = NSGradient(colors: [
    NSColor(srgbRed: 0.42, green: 0.32, blue: 0.95, alpha: 1.0),
    NSColor(srgbRed: 0.18, green: 0.55, blue: 0.98, alpha: 1.0)
])!
gradient.draw(in: bgRect, angle: -60)

NSColor(white: 1.0, alpha: 0.18).setFill()
let glow = NSBezierPath(ovalIn: NSRect(x: -200, y: 380, width: 900, height: 900))
glow.fill()

let plusThickness: CGFloat = 130
let plusLength: CGFloat = 520
let centerX: CGFloat = 512
let centerY: CGFloat = 512
let barRadius: CGFloat = 60

NSColor.white.setFill()

let vBar = NSRect(
    x: centerX - plusThickness / 2,
    y: centerY - plusLength / 2,
    width: plusThickness,
    height: plusLength
)
NSBezierPath(roundedRect: vBar, xRadius: barRadius, yRadius: barRadius).fill()

let hBar = NSRect(
    x: centerX - plusLength / 2,
    y: centerY - plusThickness / 2,
    width: plusLength,
    height: plusThickness
)
NSBezierPath(roundedRect: hBar, xRadius: barRadius, yRadius: barRadius).fill()

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    FileHandle.standardError.write("Failed to encode PNG\n".data(using: .utf8)!)
    exit(1)
}

try png.write(to: URL(fileURLWithPath: outputPath))
print("Wrote \(outputPath) (\(png.count) bytes)")
