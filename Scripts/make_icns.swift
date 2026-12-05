import AppKit
import CoreGraphics
import Foundation

guard CommandLine.arguments.count >= 4 else {
    fputs("Usage: swift make_icns.swift <input_image> <output_icns_path> <preview_png>\n", stderr)
    exit(1)
}

let inputPath = CommandLine.arguments[1]
let outputIcnsPath = CommandLine.arguments[2]
let previewPath = CommandLine.arguments[3]

guard let nsImage = NSImage(contentsOfFile: inputPath),
      let sourceCG = nsImage.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
    fputs("Failed to load input image at \(inputPath)\n", stderr)
    exit(1)
}

/// Renders an authentic macOS Big Sur+ squircle app icon at `pixelSize x pixelSize`.
func renderMacOSIcon(source: CGImage, pixelSize: Int) -> CGImage? {
    let size = CGFloat(pixelSize)
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue

    guard let ctx = CGContext(
        data: nil,
        width: pixelSize,
        height: pixelSize,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: bitmapInfo
    ) else { return nil }

    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    // Official Apple macOS icon grid: ~824x824 tile inside 1024x1024 canvas (~9.76% margin each side)
    let margin = size * (100.0 / 1024.0)
    let tileRect = CGRect(x: margin, y: margin, width: size - 2 * margin, height: size - 2 * margin)
    let cornerRadius = tileRect.width * 0.2237

    let tilePath = CGPath(
        roundedRect: tileRect,
        cornerWidth: cornerRadius,
        cornerHeight: cornerRadius,
        transform: nil
    )

    // 1. Subtle ambient macOS icon shadow
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -size * 0.014),
        blur: size * 0.032,
        color: CGColor(red: 0.06, green: 0.11, blue: 0.22, alpha: 0.20)
    )
    ctx.addPath(tilePath)
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    ctx.fillPath()
    ctx.restoreGState()

    // 2. Clipped artwork inside the squircle tile (slightly zoomed 4% so emblem fills harmoniously)
    ctx.saveGState()
    ctx.addPath(tilePath)
    ctx.clip()

    let zoom: CGFloat = 1.04
    let drawW = tileRect.width * zoom
    let drawH = tileRect.height * zoom
    let drawRect = CGRect(
        x: tileRect.midX - drawW / 2,
        y: tileRect.midY - drawH / 2,
        width: drawW,
        height: drawH
    )
    ctx.draw(source, in: drawRect)

    // 3. Delicate porcelain inner border & top specular sheen for crisp white-on-white visibility
    ctx.addPath(tilePath)
    ctx.setLineWidth(max(1.0, size * (2.5 / 1024.0)))
    ctx.setStrokeColor(CGColor(red: 0.08, green: 0.16, blue: 0.30, alpha: 0.10))
    ctx.strokePath()
    ctx.restoreGState()

    return ctx.makeImage()
}

func pngData(for cgImage: CGImage) throws -> Data {
    let rep = NSBitmapImageRep(cgImage: cgImage)
    guard let data = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "make_icns", code: 2, userInfo: [NSLocalizedDescriptionKey: "PNG encoding failed"])
    }
    return data
}

func appendUInt32BE(_ value: UInt32, to data: inout Data) {
    var be = value.bigEndian
    withUnsafeBytes(of: &be) { data.append(contentsOf: $0) }
}

// Standard Apple ICNS PNG chunk types covering 16px through 1024px (1x & 2x Retina)
let icnsEntries: [(String, Int)] = [
    ("icp4", 16),   // 16x16
    ("ic11", 32),   // 16x16@2x
    ("icp5", 32),   // 32x32
    ("ic12", 64),   // 32x32@2x
    ("ic07", 128),  // 128x128
    ("ic13", 256),  // 128x128@2x
    ("ic08", 256),  // 256x256
    ("ic14", 512),  // 256x256@2x
    ("ic09", 512),  // 512x512
    ("ic10", 1024)  // 512x512@2x
]

var renderedCache: [Int: Data] = [:]
var bodyData = Data()

for (chunkType, px) in icnsEntries {
    let data: Data
    if let cached = renderedCache[px] {
        data = cached
    } else {
        guard let img = renderMacOSIcon(source: sourceCG, pixelSize: px) else {
            fputs("Failed to render \(px)px\n", stderr)
            exit(1)
        }
        data = try pngData(for: img)
        renderedCache[px] = data
        if px == 1024 {
            try data.write(to: URL(fileURLWithPath: previewPath))
        }
    }

    bodyData.append(contentsOf: chunkType.utf8)
    appendUInt32BE(UInt32(8 + data.count), to: &bodyData)
    bodyData.append(data)
}

var icnsData = Data()
icnsData.append(contentsOf: "icns".utf8)
appendUInt32BE(UInt32(8 + bodyData.count), to: &icnsData)
icnsData.append(bodyData)

try icnsData.write(to: URL(fileURLWithPath: outputIcnsPath))
print("Successfully wrote valid Apple ICNS (\(icnsData.count) bytes) to \(outputIcnsPath)")
