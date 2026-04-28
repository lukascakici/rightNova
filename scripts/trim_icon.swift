#!/usr/bin/env swift
import AppKit

guard CommandLine.arguments.count >= 3 else {
    FileHandle.standardError.write("Usage: trim_icon.swift <input.png> <output.png>\n".data(using: .utf8)!)
    exit(1)
}

let inputPath = CommandLine.arguments[1]
let outputPath = CommandLine.arguments[2]

guard let src = NSImage(contentsOfFile: inputPath),
      let tiff = src.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff) else {
    FileHandle.standardError.write("Cannot load \(inputPath)\n".data(using: .utf8)!)
    exit(1)
}

let w = rep.pixelsWide
let h = rep.pixelsHigh

func isContentPixel(_ c: NSColor) -> Bool {
    let r = c.redComponent, g = c.greenComponent, b = c.blueComponent
    let alpha = c.alphaComponent
    if alpha < 0.05 { return false }

    let minRGB = min(r, g, b)
    let maxRGB = max(r, g, b)
    let saturation = maxRGB > 0 ? (maxRGB - minRGB) / maxRGB : 0
    let lightness = (r + g + b) / 3

    if lightness > 0.85 && saturation < 0.15 { return false }
    return true
}

var minX = w, minY = h, maxX = 0, maxY = 0
let cx = w / 2, cy = h / 2

func scanAxis(stepX: Int, stepY: Int) -> Int {
    var x = cx, y = cy
    var lastContent = (cx, cy)
    while x >= 0 && x < w && y >= 0 && y < h {
        if let c = rep.colorAt(x: x, y: y), isContentPixel(c) {
            lastContent = (x, y)
        }
        x += stepX
        y += stepY
    }
    return stepX != 0 ? lastContent.0 : lastContent.1
}

let edgeRight  = scanAxis(stepX: 1,  stepY: 0)
let edgeLeft   = scanAxis(stepX: -1, stepY: 0)
let edgeBottom = scanAxis(stepX: 0,  stepY: 1)
let edgeTop    = scanAxis(stepX: 0,  stepY: -1)

minX = edgeLeft
maxX = edgeRight
minY = edgeTop
maxY = edgeBottom

guard minX < maxX, minY < maxY else {
    FileHandle.standardError.write("No content detected\n".data(using: .utf8)!)
    exit(1)
}

let cropW = maxX - minX + 1
let cropH = maxY - minY + 1
print("Detected content bounds: x=\(minX) y=\(minY) w=\(cropW) h=\(cropH) (canvas \(w)x\(h))")

let outSize: CGFloat = 1024
let outImage = NSImage(size: NSSize(width: outSize, height: outSize))
outImage.lockFocus()

NSColor.clear.set()
NSRect(x: 0, y: 0, width: outSize, height: outSize).fill()

let srcRect = NSRect(x: minX, y: h - maxY - 1, width: cropW, height: cropH)
let side = max(cropW, cropH)
let scale = outSize / CGFloat(side)
let scaledW = CGFloat(cropW) * scale
let scaledH = CGFloat(cropH) * scale
let destRect = NSRect(
    x: (outSize - scaledW) / 2,
    y: (outSize - scaledH) / 2,
    width: scaledW,
    height: scaledH
)

NSGraphicsContext.current?.imageInterpolation = .high
src.draw(in: destRect, from: srcRect, operation: .sourceOver, fraction: 1.0)

outImage.unlockFocus()

guard let outTiff = outImage.tiffRepresentation,
      let outRep = NSBitmapImageRep(data: outTiff),
      let png = outRep.representation(using: .png, properties: [:]) else {
    FileHandle.standardError.write("Failed to encode PNG\n".data(using: .utf8)!)
    exit(1)
}

try png.write(to: URL(fileURLWithPath: outputPath))
print("Wrote \(outputPath) (\(png.count) bytes, \(Int(outSize))x\(Int(outSize)))")
