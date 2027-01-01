// Renders the spatialized tile layers from the upstream vector logo (ic_launcher_foreground.xml path data):
// tile-background-{512,180}.png (flat colour) and tile-foreground-{512,180}.png (transparent, logo inside the safe area).
// Run from the repository root:  swiftc -O store/assets/src/make-tile.swift -o /tmp/make-tile && /tmp/make-tile
import Cocoa
let d = "m512 284.789466c-57.344 0-241.850182 334.568734-213.736727 391.074914 28.113454 56.50618 399.639277 55.85454 427.473457 0 27.83418-55.85455-156.39273-391.074914-213.73673-391.074914zm140.10182 342.109094c-18.24582 36.58473-261.67855 37.05018-280.11055 0-18.431997-37.05018 102.49309-256.27928 140.00873-256.27928s158.34764 219.60146 140.10182 256.27928zm-140.10182-176.128c-18.99055 0-80.24436 111.05745-70.93527 129.76873 9.30909 18.71127 132.65454 18.52509 141.87054 0s-51.85163-129.76873-70.93527-129.76873z"
// tokenizer
var toks: [String] = []
var cur = ""
for ch in d {
    if ch.isLetter { if !cur.isEmpty { toks.append(cur); cur = "" }; toks.append(String(ch)) }
    else if ch == "-" { if !cur.isEmpty { toks.append(cur) }; cur = "-" }
    else if ch == " " || ch == "," { if !cur.isEmpty { toks.append(cur); cur = "" } }
    else { cur.append(ch) }
}
if !cur.isEmpty { toks.append(cur) }
let path = CGMutablePath()
var i = 0, cmd = "", x = 0.0, y = 0.0, sx = 0.0, sy = 0.0, lcx = 0.0, lcy = 0.0, lastC = false
func num() -> Double { let v = Double(toks[i])!; i += 1; return v }
while i < toks.count {
    if toks[i].first!.isLetter { cmd = toks[i]; i += 1; if cmd == "z" { path.closeSubpath(); x = sx; y = sy; lastC = false; continue } }
    switch cmd {
    case "m": x += num(); y += num(); sx = x; sy = y; path.move(to: CGPoint(x: x, y: y)); cmd = "l"; lastC = false
    case "l": x += num(); y += num(); path.addLine(to: CGPoint(x: x, y: y)); lastC = false
    case "c":
        let x1 = x+num(), y1 = y+num(), x2 = x+num(), y2 = y+num(), ex = x+num(), ey = y+num()
        path.addCurve(to: CGPoint(x: ex, y: ey), control1: CGPoint(x: x1, y: y1), control2: CGPoint(x: x2, y: y2))
        lcx = x2; lcy = y2; x = ex; y = ey; lastC = true
    case "s":
        let x1 = lastC ? 2*x-lcx : x, y1 = lastC ? 2*y-lcy : y
        let x2 = x+num(), y2 = y+num(), ex = x+num(), ey = y+num()
        path.addCurve(to: CGPoint(x: ex, y: ey), control1: CGPoint(x: x1, y: y1), control2: CGPoint(x: x2, y: y2))
        lcx = x2; lcy = y2; x = ex; y = ey; lastC = true
    default: fatalError("cmd \(cmd)")
    }
}
let bb = path.boundingBoxOfPath
print("bbox", bb)
let out = "store/assets"
let cs = CGColorSpaceCreateDeviceRGB()

func make(alpha: Bool, file: String, S: Int = 512) {
    let ctx = CGContext(data: nil, width: S, height: S, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
        bitmapInfo: alpha ? CGImageAlphaInfo.premultipliedLast.rawValue : CGImageAlphaInfo.noneSkipLast.rawValue)!
    if !alpha {
        ctx.setFillColor(CGColor(red: 0.078, green: 0.122, blue: 0.259, alpha: 1))   // flat #141F42
        ctx.fill(CGRect(x: 0, y: 0, width: S, height: S))
    } else {
        // y-down space, fit longest side of logo to 330 px (safe area is 392)
        let k = (330.0 * Double(S) / 512.0) / Double(max(bb.width, bb.height))
        ctx.translateBy(x: 0, y: CGFloat(S)); ctx.scaleBy(x: 1, y: -1)
        ctx.translateBy(x: CGFloat(S)/2, y: CGFloat(S)/2); ctx.scaleBy(x: CGFloat(k), y: CGFloat(k))
        ctx.translateBy(x: -bb.midX, y: -bb.midY)
        ctx.addPath(path); ctx.clip()      // nonzero winding, like Android
        let g = CGGradient(colorsSpace: cs, colors: [CGColor(red: 0.667, green: 0.361, blue: 0.765, alpha: 1), CGColor(red: 0, green: 0.643, blue: 0.863, alpha: 1)] as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(g, start: CGPoint(x: 366, y: 469), end: CGPoint(x: 752, y: 692), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out + "/" + file))
}
make(alpha: false, file: "tile-background-512.png")
make(alpha: true, file: "tile-foreground-512.png")
make(alpha: false, file: "tile-background-180.png", S: 180)
make(alpha: true, file: "tile-foreground-180.png", S: 180)
