// reWW: Switch-style button icons for WW's font sheet (512x256, stored upside
// down, FNV-1a hash 0x41E7BD54; Ryujinx texdump run, 2026-12-18). Same method and
// drawings as rePOP's tools/switch-icons.swift (Sands of Time).
//
// swift tools/switch-icons.swift port/game/resot_switch_icons_data.h [preview.png]
//
// Draws original icons (no game pixels, no Nintendo artwork): dark rounded
// shapes with white letters, the look of Switch button prompts. Each icon fills
// one rectangle of the sheet (its alpha bounds, 1x sheet pixels, stored rows) at
// SCALE times the size; the runtime (resot_switch_icons.h) enlarges the sheet by
// SCALE and paints these over the Xbox glyphs. WW prints its button prompts as
// characters of this font ("Pull and hold [R] to block").
// The controls are positional by default (input_switch.c), so each icon names the
// Switch button at the same place as the Xbox one it covers:
//   Xbox A (bottom) -> B, B (right) -> A, X (left) -> Y, Y (top) -> X,
//   left/right trigger -> ZL/ZR (also the French G/D, Spanish I, Italian sx/dx
//   trigger glyphs). With RESOT_BUTTONS=letter the face icons keep their letters.
// The thumbstick glyphs stay: they already fit.
// Icons are drawn upright; the sheet is stored upside down, so the runtime flips.
import AppKit

let SCALE = 2
// mode: 0 always, 1 positional controls (default), 2 RESOT_BUTTONS=letter
struct Icon { let name: String; let x0, y0, x1, y1: Int; let text: String; let shape: Int; let mode: Int } // shape 0 circle, 1 pill
let icons: [Icon] = [
    Icon(name: "a", x0: 46, y0: 129, x1: 67, y1: 150, text: "B", shape: 0, mode: 1),
    Icon(name: "b", x0: 71, y0: 129, x1: 92, y1: 150, text: "A", shape: 0, mode: 1),
    Icon(name: "x", x0: 96, y0: 129, x1: 117, y1: 150, text: "Y", shape: 0, mode: 1),
    Icon(name: "y", x0: 121, y0: 129, x1: 142, y1: 150, text: "X", shape: 0, mode: 1),
    Icon(name: "a_letter", x0: 46, y0: 129, x1: 67, y1: 150, text: "A", shape: 0, mode: 2),
    Icon(name: "b_letter", x0: 71, y0: 129, x1: 92, y1: 150, text: "B", shape: 0, mode: 2),
    Icon(name: "x_letter", x0: 96, y0: 129, x1: 117, y1: 150, text: "X", shape: 0, mode: 2),
    Icon(name: "y_letter", x0: 121, y0: 129, x1: 142, y1: 150, text: "Y", shape: 0, mode: 2),
    Icon(name: "ltrigger", x0: 148, y0: 129, x1: 164, y1: 143, text: "ZL", shape: 1, mode: 0),
    Icon(name: "rtrigger", x0: 174, y0: 129, x1: 190, y1: 143, text: "ZR", shape: 1, mode: 0),
    Icon(name: "lt_fr", x0: 48, y0: 99, x1: 64, y1: 113, text: "ZL", shape: 1, mode: 0),
    Icon(name: "lt_es", x0: 73, y0: 99, x1: 89, y1: 113, text: "ZL", shape: 1, mode: 0),
    Icon(name: "rt_fr_es", x0: 99, y0: 99, x1: 115, y1: 113, text: "ZR", shape: 1, mode: 0),
    Icon(name: "lt_it", x0: 123, y0: 99, x1: 139, y1: 113, text: "ZL", shape: 1, mode: 0),
    Icon(name: "rt_it", x0: 149, y0: 99, x1: 165, y1: 113, text: "ZR", shape: 1, mode: 0),
]

let fill = NSColor(srgbRed: 0.17, green: 0.17, blue: 0.18, alpha: 1)
let rim = NSColor(srgbRed: 0.62, green: 0.62, blue: 0.64, alpha: 1)

func font(_ size: CGFloat) -> NSFont {
    let base = NSFont.systemFont(ofSize: size, weight: .heavy)
    if let d = base.fontDescriptor.withDesign(.rounded), let f = NSFont(descriptor: d, size: size) { return f }
    return base
}

// Straight-alpha 0xAARRGGBB pixels of one icon, upright, w*h.
func render(_ ic: Icon) -> (Int, Int, [UInt32]) {
    let w = (ic.x1 - ic.x0 + 1) * SCALE, h = (ic.y1 - ic.y0 + 1) * SCALE
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: w * 4, bitsPerPixel: 32)!
    NSGraphicsContext.saveGraphicsState()
    let ctx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = ctx
    ctx.shouldAntialias = true
    let s = CGFloat(SCALE)
    let box = NSRect(x: 0, y: 0, width: CGFloat(w), height: CGFloat(h)).insetBy(dx: 0.5 * s, dy: 0.5 * s)
    let path: NSBezierPath
    if ic.shape == 0 {
        let d = min(box.width, box.height)
        path = NSBezierPath(ovalIn: NSRect(x: box.midX - d / 2, y: box.midY - d / 2, width: d, height: d))
    } else {
        let r = min(box.width, box.height) * 0.42
        path = NSBezierPath(roundedRect: box, xRadius: r, yRadius: r)
    }
    fill.setFill(); path.fill()
    rim.setStroke(); path.lineWidth = 0.9 * s
    let inner = path.copy() as! NSBezierPath
    inner.addClip()
    path.lineWidth = 1.8 * s; path.stroke() // half of it inside the shape
    // letters: as tall as about half the shape
    let tall = min(box.width, box.height)
    let symbol = ic.text == "+" || ic.text == "\u{2212}"
    var size = tall * (symbol ? 1.0 : ic.text.count > 1 ? 0.52 : 0.66)
    var attrs: [NSAttributedString.Key: Any] = [.font: font(size), .foregroundColor: NSColor.white]
    var str = NSAttributedString(string: ic.text, attributes: attrs)
    while str.size().width > box.width * 0.8 && size > 4 {
        size -= 0.5
        attrs[.font] = font(size)
        str = NSAttributedString(string: ic.text, attributes: attrs)
    }
    // centre on the cap height, not the line box
    let f = attrs[.font] as! NSFont
    let capMid = f.capHeight / 2
    let sz = str.size()
    let baseline = box.midY - capMid
    str.draw(at: NSPoint(x: box.midX - sz.width / 2, y: baseline + f.descender))
    NSGraphicsContext.restoreGraphicsState()
    var out = [UInt32](repeating: 0, count: w * h)
    let data = rep.bitmapData!
    let fr = UInt32(0x2B), fg = UInt32(0x2B), fb = UInt32(0x2E)
    for y in 0..<h {
        for x in 0..<w {
            let o = y * rep.bytesPerRow + x * 4
            let a = UInt32(data[o + 3])
            if a == 0 { out[y * w + x] = (fr << 16) | (fg << 8) | fb; continue }
            // unpremultiply
            func u(_ c: UInt8) -> UInt32 { min(255, (UInt32(c) * 255 + a / 2) / a) }
            out[y * w + x] = (a << 24) | (u(data[o]) << 16) | (u(data[o + 1]) << 8) | u(data[o + 2])
        }
    }
    return (w, h, out)
}

let args = CommandLine.arguments
var text = """
/* Generated by tools/switch-icons.swift -- do not edit. Original drawings (dark
 * rounded shapes, white letters); no game pixels. Rectangles are in 1x pixels of
 * WW's font sheet (512x256, stored upside down); pixels are 0xAARRGGBB,
 * straight alpha, upright, \(SCALE)x the rectangle's size. */
#ifndef RESOT_SWITCH_ICONS_DATA_INCLUDED
#define RESOT_SWITCH_ICONS_DATA_INCLUDED
#define RESOT_SWITCH_ICONS_SCALE \(SCALE)u
#define RESOT_SWITCH_ICONS_DATA_HASH 0x41E7BD54u
#define RESOT_SWITCH_ICONS_DATA_W 512u
#define RESOT_SWITCH_ICONS_DATA_H 256u
#define RESOT_SWITCH_ICONS_HAS_MODE 1

"""
var table = "static const struct { uint16_t x0, y0, x1, y1; const uint32_t *px; uint8_t mode; } s_resot_switch_icons[] = {\n"
var previews: [(Int, Int, [UInt32])] = []
for ic in icons {
    let (w, h, px) = render(ic)
    previews.append((w, h, px))
    text += "static const uint32_t s_resot_switch_icon_\(ic.name)[\(w * h)] = { /* \(ic.text) */\n"
    for row in stride(from: 0, to: px.count, by: 8) {
        text += "    " + px[row..<min(row + 8, px.count)].map { String(format: "0x%08X,", $0) }.joined(separator: " ") + "\n"
    }
    text += "};\n"
    table += "    { \(ic.x0), \(ic.y0), \(ic.x1), \(ic.y1), s_resot_switch_icon_\(ic.name), \(ic.mode) },\n"
}
text += "\n" + table + "};\n"
text += "#endif\n"
try! text.write(toFile: args[1], atomically: true, encoding: .utf8)
print("wrote \(args[1]): \(icons.count) icons")

if args.count > 2 { // preview: icons on grey and on cream, 4x
    let z = 4, pad = 8
    let W = previews.reduce(0) { $0 + $1.0 * z + pad } + pad, H = (previews.map { $0.1 }.max()! * z + pad) * 2 + pad
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: W * 4, bitsPerPixel: 32)!
    let d = rep.bitmapData!
    for y in 0..<H { for x in 0..<W {
        let o = y * W * 4 + x * 4
        let bg: [UInt8] = y < H / 2 ? [60, 70, 85] : [221, 204, 164]
        d[o] = bg[0]; d[o + 1] = bg[1]; d[o + 2] = bg[2]; d[o + 3] = 255
    } }
    for half in 0..<2 {
        var x0 = pad
        for (w, h, px) in previews {
            let y0 = pad + half * (H / 2)
            for y in 0..<(h * z) { for x in 0..<(w * z) {
                let p = px[(y / z) * w + x / z]
                let a = Double(p >> 24) / 255
                let o = (y0 + y) * W * 4 + (x0 + x) * 4
                d[o] = UInt8(Double((p >> 16) & 255) * a + Double(d[o]) * (1 - a))
                d[o + 1] = UInt8(Double((p >> 8) & 255) * a + Double(d[o + 1]) * (1 - a))
                d[o + 2] = UInt8(Double(p & 255) * a + Double(d[o + 2]) * (1 - a))
            } }
            x0 += w * z + pad
        }
    }
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: args[2]))
    print("preview \(args[2])")
}
