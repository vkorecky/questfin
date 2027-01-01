// Renders the Dashboard cover art (2560x1440, source for the square/portrait crops) and the hero cover (3000x900).
// Run from the repository root:  swiftc -O store/assets/src/make-cover.swift -o /tmp/make-cover && /tmp/make-cover
// Title sizes were chosen to stay inside the Dashboard safe zones (checked 2027-01-01).
import Cocoa
func render(w: Int, h: Int, iconPx: CGFloat, font: CGFloat, path: String) {
    let cs = CGColorSpaceCreateDeviceRGB()
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    let grad = CGGradient(colorsSpace: cs, colors: [CGColor(red: 0.04, green: 0.07, blue: 0.14, alpha: 1), CGColor(red: 0.14, green: 0.18, blue: 0.36, alpha: 1)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: CGFloat(h)), end: CGPoint(x: CGFloat(w), y: 0), options: [])
    let icon = NSImage(contentsOfFile: "store/assets/icon.png")!
    let gap = font * 0.25
    let total = iconPx + gap + font
    let top = (CGFloat(h) + total) / 2           // y of top edge of block (CG origin bottom-left)
    let iconRect = CGRect(x: (CGFloat(w) - iconPx) / 2, y: top - iconPx, width: iconPx, height: iconPx)
    ctx.saveGState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    NSBezierPath(roundedRect: iconRect, xRadius: iconPx * 0.22, yRadius: iconPx * 0.22).addClip()
    icon.draw(in: iconRect)
    ctx.restoreGState()
    let f = CTFontCreateWithName("HelveticaNeue-Bold" as CFString, font, nil)
    let attrs: [NSAttributedString.Key: Any] = [kCTFontAttributeName as NSAttributedString.Key: f, kCTForegroundColorAttributeName as NSAttributedString.Key: CGColor(red: 1, green: 1, blue: 1, alpha: 1)]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: "Questfin", attributes: attrs))
    let width = CTLineGetTypographicBounds(line, nil, nil, nil)
    ctx.textPosition = CGPoint(x: (CGFloat(w) - CGFloat(width)) / 2, y: top - iconPx - gap - font * 0.8)
    CTLineDraw(line, ctx)
    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
let out = "store/assets"
render(w: 2560, h: 1440, iconPx: 500, font: 150, path: out + "/cover-2560x1440.png")
render(w: 3000, h: 900,  iconPx: 290, font: 115, path: out + "/hero-3000x900.png")
