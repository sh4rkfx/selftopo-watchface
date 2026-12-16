// Generates the face's bitmap fonts (AngelCode .fnt + .png) from the two source TTFs.
//
//   swift tools/fonts/make-fonts.swift <BebasNeue-Regular.ttf> <tabler-icons.ttf> resources/fonts
//
// Digit fonts are sized by cap height (the height of a digit). The icon font renders Tabler
// outline icons into 14 × 14 cells, one character per icon. Sources and licences: LICENSES.md.
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

struct Glyph {
    let id: Int
    let image: CGImage
    let xoffset: Int
    let yoffset: Int
    let xadvance: Int
}

func loadFont(_ path: String) -> CGFont {
    guard let provider = CGDataProvider(url: URL(fileURLWithPath: path) as CFURL), let font = CGFont(provider) else {
        fatalError("cannot read font \(path)")
    }
    return font
}

// Renders a closure into a greyscale coverage image of the given size.
func render(width: Int, height: Int, _ draw: (CGContext) -> Void) -> CGImage {
    let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    ctx.setFillColor(gray: 0, alpha: 1)
    ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
    ctx.setFillColor(gray: 1, alpha: 1)
    ctx.setStrokeColor(gray: 1, alpha: 1)
    ctx.setShouldAntialias(true)
    draw(ctx)
    return ctx.makeImage()!
}

func drawGlyph(_ ctx: CGContext, _ font: CTFont, _ glyph: CGGlyph, at point: CGPoint) {
    var g = glyph
    var p = point
    CTFontDrawGlyphs(font, &g, &p, 1, ctx)
}

// A digit font: every character is a cell of lineHeight rows; the baseline sits at `base`.
func digitFont(_ cg: CGFont, capHeight: Int, chars: String) -> (glyphs: [Glyph], base: Int, lineHeight: Int) {
    let probe = CTFontCreateWithGraphicsFont(cg, 100, nil, nil)
    let size = CGFloat(capHeight) * 100 / CTFontGetCapHeight(probe)
    let font = CTFontCreateWithGraphicsFont(cg, size, nil, nil)
    let base = capHeight + 2
    let descent = max(2, Int(ceil(CTFontGetDescent(font) * 0.3)))
    let lineHeight = base + descent
    var glyphs: [Glyph] = []
    for scalar in chars.unicodeScalars {
        var unichar = [UniChar](String(scalar).utf16)
        var glyph = CGGlyph(0)
        guard CTFontGetGlyphsForCharacters(font, &unichar, &glyph, 1) else { fatalError("missing \(scalar)") }
        var advance = CGSize.zero
        CTFontGetAdvancesForGlyphs(font, .horizontal, &glyph, &advance, 1)
        let width = max(1, Int(advance.width.rounded()))
        let image = render(width: width, height: lineHeight) { ctx in
            drawGlyph(ctx, font, glyph, at: CGPoint(x: 0, y: CGFloat(lineHeight - base)))
        }
        glyphs.append(Glyph(id: Int(scalar.value), image: image, xoffset: 0, yoffset: 0, xadvance: width + 1))
    }
    return (glyphs, base, lineHeight)
}

// The icon font: characters A, B, … in the order of `icons`; each entry lists the Tabler glyph
// names drawn into the cell with their scale and offset (for composed icons).
func iconFont(_ cg: CGFont, cell: Int, icons: [[(String, CGFloat, CGFloat, CGFloat)]]) -> [Glyph] {
    var glyphs: [Glyph] = []
    for (index, parts) in icons.enumerated() {
        let image = render(width: cell, height: cell) { ctx in
            for (name, scale, dx, dy) in parts {
                if name == "@sunrise" || name == "@sunset" {
                    drawSunEvent(ctx, cell: cell, rising: name == "@sunrise")
                    continue
                }
                if name == "@heart" {
                    drawHeart(ctx, cell: cell)
                    continue
                }
                let glyph = cg.getGlyphWithGlyphName(name: name as CFString)
                guard glyph != 0 else { fatalError("missing icon \(name)") }
                let size = CGFloat(cell) * scale
                let font = CTFontCreateWithGraphicsFont(cg, size, nil, nil)
                // Tabler glyphs fill the em square from the descender up; centre them in the cell.
                var g = glyph
                let box = CTFontGetBoundingRectsForGlyphs(font, .horizontal, &g, nil, 1)
                let x = (CGFloat(cell) - size) / 2 + dx * CGFloat(cell) - box.minX + (size - box.width) / 2
                let y = (CGFloat(cell) - size) / 2 - dy * CGFloat(cell) - box.minY + (size - box.height) / 2
                drawGlyph(ctx, font, glyph, at: CGPoint(x: x, y: y))
            }
        }
        glyphs.append(Glyph(id: 65 + index, image: image, xoffset: 0, yoffset: 0, xadvance: cell + 2))
    }
    return glyphs
}

// Sunrise and sunset drawn as paths in a 14 px cell (y up): horizon, half sun, and an arrow
// above it pointing up (rising) or down (setting). Tabler's own arrows vanish at this size.
func drawSunEvent(_ ctx: CGContext, cell: Int, rising: Bool) {
    let c = CGFloat(cell)
    ctx.setLineWidth(1.5)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: 1, y: 1.75))
    ctx.addLine(to: CGPoint(x: c - 1, y: 1.75))
    ctx.strokePath()
    ctx.addArc(center: CGPoint(x: c / 2, y: 1.75), radius: 3.5, startAngle: 0, endAngle: .pi, clockwise: false)
    ctx.strokePath()
    let top = c - 1.0, bottom = 7.75
    ctx.move(to: CGPoint(x: c / 2, y: bottom))
    ctx.addLine(to: CGPoint(x: c / 2, y: top))
    let tip = rising ? top : bottom
    let back: CGFloat = rising ? -2.5 : 2.5
    ctx.move(to: CGPoint(x: c / 2 - 2.5, y: tip + back))
    ctx.addLine(to: CGPoint(x: c / 2, y: tip))
    ctx.addLine(to: CGPoint(x: c / 2 + 2.5, y: tip + back))
    ctx.strokePath()
}

// Hard edges for small sizes: the 64-colour display cannot show anti-aliased edges cleanly,
// so coverage of at least `cut` becomes a full pixel and anything less none.
func crisp(_ image: CGImage, cut: UInt8 = 115) -> CGImage {
    let w = image.width, h = image.height
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w,
                        space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    let pixels = ctx.data!.bindMemory(to: UInt8.self, capacity: w * h)
    for i in 0..<(w * h) { pixels[i] = pixels[i] >= cut ? 255 : 0 }
    return ctx.makeImage()!
}

func crisp(_ glyphs: [Glyph]) -> [Glyph] {
    glyphs.map { Glyph(id: $0.id, image: crisp($0.image), xoffset: $0.xoffset, yoffset: $0.yoffset, xadvance: $0.xadvance) }
}

// A filled heart in a 14 px cell (y up): two circles on top of a point. Tabler's heart is an
// outline only.
func drawHeart(_ ctx: CGContext, cell: Int) {
    let c = CGFloat(cell)
    let r = c * 0.25
    ctx.addEllipse(in: CGRect(x: c * 0.29 - r, y: c * 0.66 - r, width: 2 * r, height: 2 * r))
    ctx.addEllipse(in: CGRect(x: c * 0.71 - r, y: c * 0.66 - r, width: 2 * r, height: 2 * r))
    ctx.fillPath()
    ctx.move(to: CGPoint(x: c * 0.06, y: c * 0.6))
    ctx.addLine(to: CGPoint(x: c * 0.94, y: c * 0.6))
    ctx.addLine(to: CGPoint(x: c * 0.5, y: c * 0.08))
    ctx.closePath()
    ctx.fillPath()
}

// Packs the glyphs into one row-wrapped atlas and writes name.png and name.fnt.
func write(name: String, glyphs: [Glyph], base: Int, lineHeight: Int, to dir: String) {
    let maxWidth = 256
    var x = 0, y = 0, rowHeight = 0
    var places: [(Int, Int)] = []
    for g in glyphs {
        if x + g.image.width > maxWidth { x = 0; y += rowHeight + 1; rowHeight = 0 }
        places.append((x, y))
        x += g.image.width + 1
        rowHeight = max(rowHeight, g.image.height)
    }
    let width = maxWidth, height = y + rowHeight
    // White glyphs, coverage as alpha.
    let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    for (g, (px, py)) in zip(glyphs, places) {
        let rect = CGRect(x: px, y: height - py - g.image.height, width: g.image.width, height: g.image.height)
        ctx.saveGState()
        ctx.clip(to: rect, mask: g.image)
        ctx.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        ctx.fill(rect)
        ctx.restoreGState()
    }
    let url = URL(fileURLWithPath: "\(dir)/\(name).png")
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
    guard CGImageDestinationFinalize(dest) else { fatalError("cannot write \(url.path)") }

    var fnt = "info face=\"\(name)\" size=\(lineHeight) bold=0 italic=0 charset=\"\" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1\n"
    fnt += "common lineHeight=\(lineHeight) base=\(base) scaleW=\(width) scaleH=\(height) pages=1 packed=0\n"
    fnt += "page id=0 file=\"\(name).png\"\n"
    fnt += "chars count=\(glyphs.count)\n"
    for (g, (px, py)) in zip(glyphs, places) {
        fnt += "char id=\(g.id) x=\(px) y=\(py) width=\(g.image.width) height=\(g.image.height) xoffset=\(g.xoffset) yoffset=\(g.yoffset) xadvance=\(g.xadvance) page=0 chnl=15\n"
    }
    try! fnt.write(toFile: "\(dir)/\(name).fnt", atomically: true, encoding: .utf8)
    print("\(name): \(glyphs.count) glyphs, atlas \(width)×\(height), base \(base), line \(lineHeight)")
}

let args = CommandLine.arguments
guard args.count == 4 else {
    print("usage: make-fonts.swift <BebasNeue-Regular.ttf> <tabler-icons.ttf> <out dir>")
    exit(2)
}
let bebas = loadFont(args[1])
let tabler = loadFont(args[2])
let out = args[3]

let digits = "0123456789:.,°%–-"
for (name, cap) in [("digits44", 44), ("digits15", 15), ("digits11", 11)] {
    let f = digitFont(bebas, capHeight: cap, chars: digits)
    // The clock stays anti-aliased; the small sizes get hard edges.
    write(name: name, glyphs: cap > 20 ? f.glyphs : crisp(f.glyphs), base: f.base, lineHeight: f.lineHeight, to: out)
}

// Order must match Icons.mc: A battery, B sunrise, C sunset, D mountain, E bolt, F stress,
// G steps, H calories, I heart, J–P the weather icons clear … fog.
let one: (String) -> [(String, CGFloat, CGFloat, CGFloat)] = { [($0, 1.0, 0, 0)] }
let icons: [[(String, CGFloat, CGFloat, CGFloat)]] = [
    // Sunrise, sunset and the filled heart are drawn as paths. Rain, snow and
    // storm use single symbols because the drops of the cloud variants merge at this size.
    one("battery"),
    [("@sunrise", 1, 0, 0)],
    [("@sunset", 1, 0, 0)],
    one("mountain"), one("bolt"), one("brain"), one("walk"), one("flame"), [("@heart", 1, 0, 0)],
    one("sun"),
    [("sun", 0.6, 0.2, -0.2), ("cloud", 0.85, -0.08, 0.1)],
    one("cloud"), one("droplets"), one("snowflake"), one("cloud-bolt"), one("mist"),
]
let iconGlyphs = crisp(iconFont(tabler, cell: 14, icons: icons))
write(name: "icons14", glyphs: iconGlyphs, base: 14, lineHeight: 14, to: out)
