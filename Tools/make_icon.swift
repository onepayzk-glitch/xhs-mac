//
//  make_icon.swift
//  生成本地图标素材（不依赖任何外部素材，纯代码绘制）。
//  用法：swift make_icon.swift <输出目录>
//

import AppKit

let outputDirectory = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "./iconset"
let canvas: CGFloat = 1024

func drawIcon(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    guard let context = NSGraphicsContext.current?.cgContext else {
        image.unlockFocus()
        return image
    }
    context.setShouldAntialias(true)

    let scale = size / canvas

    // 底板：Big Sur 之后的圆角方形规范（内容四周留白约 5%）
    let inset = 56 * scale
    let plateRect = NSRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
    let radius = 210 * scale
    let plate = NSBezierPath(roundedRect: plateRect, xRadius: radius, yRadius: radius)

    let gradient = NSGradient(colors: [
        NSColor(srgbRed: 1.00, green: 0.31, blue: 0.36, alpha: 1),
        NSColor(srgbRed: 0.90, green: 0.10, blue: 0.20, alpha: 1)
    ])
    gradient?.draw(in: plate, angle: -78)

    // 纸张：白色圆角卡片
    let paperW = 470 * scale
    let paperH = 520 * scale
    let paperRect = NSRect(
        x: (size - paperW) / 2,
        y: (size - paperH) / 2 + 18 * scale,
        width: paperW,
        height: paperH
    )
    let paperPath = NSBezierPath(roundedRect: paperRect, xRadius: 62 * scale, yRadius: 62 * scale)
    NSColor.white.setFill()
    paperPath.fill()

    // 纸张上的两条红色横线（笔记感）
    let lineColor = NSColor(srgbRed: 0.95, green: 0.20, blue: 0.27, alpha: 1)
    lineColor.setFill()

    let lineH = 34 * scale
    let lineX = paperRect.minX + 72 * scale
    let lineWidths: [CGFloat] = [326, 250]
    var lineY = paperRect.maxY - 150 * scale

    for width in lineWidths {
        let lineRect = NSRect(x: lineX, y: lineY, width: width * scale, height: lineH)
        NSBezierPath(roundedRect: lineRect, xRadius: lineH / 2, yRadius: lineH / 2).fill()
        lineY -= 96 * scale
    }

    // 底部一颗小圆点，作为"标记"
    let dotSize = 46 * scale
    let dotRect = NSRect(
        x: lineX,
        y: paperRect.minY + 96 * scale,
        width: dotSize,
        height: dotSize
    )
    NSBezierPath(ovalIn: dotRect).fill()

    image.unlockFocus()
    return image
}

func writePNG(_ image: NSImage, pixelSize: Int, to url: URL) {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { return }

    rep.size = NSSize(width: pixelSize, height: pixelSize)

    NSGraphicsContext.saveGraphicsState()
    if let ctx = NSGraphicsContext(bitmapImageRep: rep) {
        NSGraphicsContext.current = ctx
        image.draw(in: NSRect(x: 0, y: 0, width: pixelSize, height: pixelSize))
        ctx.flushGraphics()
    }
    NSGraphicsContext.restoreGraphicsState()

    if let data = rep.representation(using: .png, properties: [:]) {
        try? data.write(to: url)
    }
}

let fm = FileManager.default
try? fm.createDirectory(atPath: outputDirectory, withIntermediateDirectories: true)
let iconsetURL = URL(fileURLWithPath: outputDirectory)
    .appendingPathComponent("AppIcon.iconset")
try? fm.removeItem(at: iconsetURL)
try? fm.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let master = drawIcon(size: canvas)

let variants: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

for (name, pixel) in variants {
    writePNG(master, pixelSize: pixel, to: iconsetURL.appendingPathComponent(name))
}

print("图标已生成：\(iconsetURL.path)")
