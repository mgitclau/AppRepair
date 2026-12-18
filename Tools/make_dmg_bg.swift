// 生成安裝包背景 Packaging/dmg-bg.png（640x420 @2x）：swift Tools/make_dmg_bg.swift
import AppKit
let W: CGFloat = 640, H: CGFloat = 470, sc: CGFloat = 2
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W*sc), pixelsHigh: Int(H*sc), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: W, height: H)
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGradient(starting: NSColor(white: 0.99, alpha: 1), ending: NSColor(red: 0.93, green: 0.96, blue: 0.97, alpha: 1))!.draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -90)
// 箭頭（Finder 座標 y 向下，圖示中心 y=150 → 這裡 y = H-150）
let ay = H - 150
let c = NSColor(red: 0.10, green: 0.55, blue: 0.70, alpha: 0.85)
c.setStroke(); c.setFill()
let line = NSBezierPath(); line.lineWidth = 5; line.lineCapStyle = .round
line.move(to: NSPoint(x: 250, y: ay)); line.line(to: NSPoint(x: 375, y: ay)); line.stroke()
let head = NSBezierPath(); head.move(to: NSPoint(x: 395, y: ay)); head.line(to: NSPoint(x: 372, y: ay+14)); head.line(to: NSPoint(x: 372, y: ay-14)); head.close(); head.fill()
func text(_ s: String, _ y: CGFloat, _ size: CGFloat, _ color: NSColor, bold: Bool = false) {
    let p = NSMutableParagraphStyle(); p.alignment = .center
    let a: [NSAttributedString.Key: Any] = [.font: bold ? NSFont.boldSystemFont(ofSize: size) : NSFont.systemFont(ofSize: size), .foregroundColor: color, .paragraphStyle: p]
    (s as NSString).draw(in: NSRect(x: 0, y: H - y - size*1.4, width: W, height: size*1.6), withAttributes: a)
}
text("拖到「應用程式」安裝 · Drag to Applications to install", 40, 15, NSColor(white: 0.25, alpha: 1), bold: true)
// 分隔線
NSColor(white: 0, alpha: 0.08).setFill(); NSRect(x: 60, y: H - 258, width: W - 120, height: 1).fill()
text("打不開？雙擊下方「一鍵安裝」/ 打不开？双击「一鍵安裝」/ Won't open? Double-click Install", 270, 12, NSColor(white: 0.4, alpha: 1))
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "Packaging/dmg-bg.png"))
