// Draws every platform's app icon from app_icon.svg. Run on macOS, from the
// repository root:  swift tool/app_icon/make_icons.swift
import AppKit

let source = "tool/app_icon/app_icon.svg"
guard let drawing = NSImage(contentsOfFile: source) else {
    fatalError("Could not read \(source)")
}

/// Renders the icon as a PNG. `margin` is the empty border of the 1024 px
/// drawing that stays outside the picture.
func png(_ size: Int, margin: CGFloat = 0) -> Data {
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let scale = CGFloat(size) / (1024 - 2 * margin)
    let side = 1024 * scale
    drawing.draw(
        in: NSRect(x: -margin * scale, y: -margin * scale,
                   width: side, height: side))
    NSGraphicsContext.restoreGraphicsState()
    return bitmap.representation(using: .png, properties: [:])!
}

/// A Windows .ico holding one PNG per size.
func ico(_ sizes: [Int]) -> Data {
    var header = Data()
    func append<T: FixedWidthInteger>(_ value: T) {
        withUnsafeBytes(of: value.littleEndian) { header.append(contentsOf: $0) }
    }
    let images = sizes.map { png($0, margin: 100) }
    append(UInt16(0))
    append(UInt16(1))
    append(UInt16(sizes.count))
    var offset = 6 + 16 * sizes.count
    for (size, image) in zip(sizes, images) {
        // A width or height of 256 is written as 0.
        append(UInt8(size % 256))
        append(UInt8(size % 256))
        append(UInt8(0))
        append(UInt8(0))
        append(UInt16(1))
        append(UInt16(32))
        append(UInt32(image.count))
        append(UInt32(offset))
        offset += image.count
    }
    return images.reduce(header, +)
}

func write(_ data: Data, _ path: String) {
    do {
        try data.write(to: URL(fileURLWithPath: path))
    } catch {
        fatalError("Could not write \(path): \(error)")
    }
}

let macIcons = "macos/Runner/Assets.xcassets/AppIcon.appiconset"
for size in [16, 32, 64, 128, 256, 512, 1024] {
    write(png(size), "\(macIcons)/app_icon_\(size).png")
}
write(ico([16, 24, 32, 48, 64, 128, 256]),
      "windows/runner/resources/app_icon.ico")
write(png(256, margin: 100), "linux/runner/resources/app_icon.png")
// Shown at the top of the navigation rail.
write(png(128, margin: 100), "assets/app_icon.png")
print("Icons written.")
