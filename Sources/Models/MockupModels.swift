import UIKit

enum MockDevice: String, CaseIterable, Identifiable {
    case iphone
    case mac
    case card

    var id: String { rawValue }

    /// Mac 窗口样机是 Pro 功能；iPhone 与圆角卡片免费可用。
    var isPro: Bool { self == .mac }

    var titleKey: String {
        switch self {
        case .iphone: return "iPhone 16 Pro titanium"
        case .mac: return "Mac window"
        case .card: return "Rounded card"
        }
    }
}

struct MockGradient: Identifiable {
    let id: String
    let colors: [String]
    let nameKey: String
}

struct MockSolid: Identifiable {
    let id: String
    let nameKey: String
    let isLight: Bool
}

enum MockBackground: Equatable {
    case gradient(String)
    case solid(String)

    /// 所有渐变背景都是 Pro 功能；纯色免费可用。
    var isPro: Bool {
        if case .gradient = self { return true }
        return false
    }

    var id: String {
        switch self {
        case .gradient(let id): return "grad-\(id)"
        case .solid(let hex): return "solid-\(hex)"
        }
    }
}

enum MockCatalog {
    static let gradients: [MockGradient] = [
        MockGradient(id: "aurora", colors: ["5B6CFF", "9A6CFF", "FF8FB1"], nameKey: "Aurora"),
        MockGradient(id: "sunset", colors: ["FF7A59", "FFAF5C", "FFE0A3"], nameKey: "Sunset"),
        MockGradient(id: "ocean", colors: ["0EA5E9", "3B82F6", "1E1B4B"], nameKey: "Ocean"),
        MockGradient(id: "mint", colors: ["2DD4BF", "22C55E", "0F766E"], nameKey: "Mint"),
        MockGradient(id: "dusk", colors: ["111827", "312E81", "7C3AED"], nameKey: "Dusk"),
        MockGradient(id: "peach", colors: ["FFE1D6", "FFB3C1", "C7B8FF"], nameKey: "Peach")
    ]

    static let solids: [MockSolid] = [
        MockSolid(id: "FFFFFF", nameKey: "White", isLight: true),
        MockSolid(id: "0B0B0F", nameKey: "Black", isLight: false),
        MockSolid(id: "F1EDE6", nameKey: "Warm sand", isLight: true),
        MockSolid(id: "E7E9EE", nameKey: "Fog gray", isLight: true),
        MockSolid(id: "C8431F", nameKey: "Vermilion", isLight: false),
        MockSolid(id: "1E3A8A", nameKey: "Cobalt", isLight: false)
    ]

    /// 免费版的默认底色：暖米。
    static let defaultBackground: MockBackground = .solid("F1EDE6")

    static func gradient(_ id: String) -> MockGradient? {
        gradients.first { $0.id == id }
    }

    static func solid(_ hex: String) -> MockSolid? {
        solids.first { $0.id == hex }
    }
}

struct MockupSpec: Equatable {
    var device: MockDevice = .iphone
    var background: MockBackground = MockCatalog.defaultBackground
    var padding: CGFloat = 72
    var radius: CGFloat = 30
    var shadow: CGFloat = 60
}

enum MockupRenderer {
    /// Logical canvas size of the finished mockup for a given screenshot.
    static func canvasSize(source: CGSize, spec: MockupSpec) -> CGSize {
        let aspect = source.height / max(1, source.width)
        switch spec.device {
        case .iphone:
            let sW: CGFloat = 560
            let sH = (sW * 19.5 / 9).rounded()
            let bez: CGFloat = 14, ft: CGFloat = 17
            let oW = sW + 2 * (bez + ft)
            let oH = sH + 2 * (bez + ft)
            return CGSize(width: oW + 2 * spec.padding, height: oH + 2 * spec.padding)
        case .mac:
            let winW: CGFloat = 780
            let bar: CGFloat = 46
            let clamped = min(max(aspect, 0.42), 1.3)
            let cH = (winW * clamped).rounded()
            return CGSize(width: winW + 2 * spec.padding, height: bar + cH + 2 * spec.padding)
        case .card:
            let cw: CGFloat = aspect < 1 ? 640 : 600
            let ch = (cw * aspect).rounded()
            return CGSize(width: cw + 2 * spec.padding, height: ch + 2 * spec.padding)
        }
    }

    /// Render the mockup. `longSide` is the pixel length of the longest side (1100 preview / 2400 HD export).
    static func render(source: UIImage, spec: MockupSpec, longSide: CGFloat = 1100) -> UIImage {
        let logical = canvasSize(source: source.size, spec: spec)
        let scale = max(0.1, longSide / max(logical.width, logical.height))
        return ImageUtil.render(size: logical, scale: scale) { ctx, size in
            paintBackground(ctx, size: size, background: spec.background)
            switch spec.device {
            case .iphone:
                drawIphone(ctx, size: size, source: source, spec: spec)
            case .mac:
                drawMac(ctx, size: size, source: source, spec: spec)
            case .card:
                drawCard(ctx, size: size, source: source, spec: spec)
            }
        }
    }

    private static func paintBackground(_ ctx: CGContext, size: CGSize, background: MockBackground) {
        let full = CGRect(origin: .zero, size: size)
        switch background {
        case .solid(let hex):
            ctx.saveGState()
            ctx.setFillColor(UIColor(hex: hex).cgColor)
            ctx.fill(full)
            ctx.restoreGState()
        case .gradient(let id):
            let gradient = MockCatalog.gradient(id) ?? MockCatalog.gradients[0]
            let colors = gradient.colors.map { UIColor(hex: $0) }
            let rectColors: [UIColor] = colors.count >= 3 ? [colors[0], colors[1], colors[2]] : colors
            let locs: [CGFloat] = rectColors.count >= 3 ? [0, 0.55, 1] : [0, 1]
            let cgColors = rectColors.map { $0.cgColor } as CFArray
            guard let space = CGColorSpace(name: CGColorSpace.sRGB),
                  let cg = CGGradient(colorsSpace: space, colors: cgColors, locations: locs) else { return }
            ctx.saveGState()
            ctx.clip(to: full)
            ctx.drawLinearGradient(cg, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            ctx.restoreGState()
            let glowCenter = CGPoint(x: size.width * 0.18, y: size.height * 0.08)
            ImageUtil.radialGlow(ctx, center: glowCenter, radius: max(size.width, size.height) * 0.7,
                                 color: UIColor.white.withAlphaComponent(0.22))
        }
    }

    private static func drawIphone(_ ctx: CGContext, size: CGSize, source: UIImage, spec: MockupSpec) {
        let p = spec.padding
        let sW: CGFloat = 560
        let sH = (sW * 19.5 / 9).rounded()
        let sr = 50 + spec.radius * 0.45
        let bez: CGFloat = 14, ft: CGFloat = 17
        let oW = sW + 2 * (bez + ft)
        let oH = sH + 2 * (bez + ft)
        let orx = sr + bez + ft
        let x = p, y = p
        let sh = spec.shadow / 100

        // 侧键
        let metal = UIColor(hex: "8F8A84")
        ImageUtil.fillRounded(ctx, CGRect(x: x - 4, y: y + 150, width: 7, height: 46), radius: 3, color: metal)
        ImageUtil.fillRounded(ctx, CGRect(x: x - 4, y: y + 230, width: 7, height: 84), radius: 3, color: metal)
        ImageUtil.fillRounded(ctx, CGRect(x: x - 4, y: y + 330, width: 7, height: 84), radius: 3, color: metal)
        ImageUtil.fillRounded(ctx, CGRect(x: x + oW - 3, y: y + 255, width: 7, height: 120), radius: 3, color: metal)

        // 钛金属外框 + 投影
        let outer = CGRect(x: x, y: y, width: oW, height: oH)
        ctx.saveGState()
        if sh > 0 {
            ctx.setShadow(offset: CGSize(width: 0, height: 28 * sh), blur: 64 * sh,
                          color: UIColor.black.withAlphaComponent(0.44 * sh).cgColor)
        }
        ImageUtil.fillRounded(ctx, outer, radius: orx, color: UIColor(hex: "9C9791"))
        ctx.restoreGState()

        ctx.saveGState()
        ctx.addPath(ImageUtil.roundedPath(outer, radius: orx).cgPath)
        ctx.clip()
        ImageUtil.linearGradient(ctx, rect: outer,
                                 colors: [UIColor(hex: "D9D5CE"), UIColor(hex: "9C9791"), UIColor(hex: "EDE9E2"),
                                          UIColor(hex: "837E78"), UIColor(hex: "C9C4BD"), UIColor(hex: "6F6A65")],
                                 locations: [0, 0.22, 0.45, 0.62, 0.82, 1])
        ctx.restoreGState()
        ImageUtil.strokeRounded(ctx, outer.insetBy(dx: 1.2, dy: 1.2), radius: max(0, orx - 1.2),
                                color: UIColor.white.withAlphaComponent(0.4), lineWidth: 1.4)

        // 黑色边框
        let bezel = CGRect(x: x + ft, y: y + ft, width: oW - 2 * ft, height: oH - 2 * ft)
        ImageUtil.fillRounded(ctx, bezel, radius: orx - ft, color: UIColor(hex: "08080A"))

        // 屏幕
        let sx = bezel.minX + bez, sy = bezel.minY + bez
        let screen = CGRect(x: sx, y: sy, width: sW, height: sH)
        ImageUtil.drawAspectFill(ctx, image: source, in: screen, cornerRadius: sr)
        ImageUtil.strokeRounded(ctx, screen, radius: sr, color: UIColor.white.withAlphaComponent(0.10), lineWidth: 1.2)

        // 灵动岛
        let iw = sW * 0.30
        let ih = iw * 0.285
        let island = CGRect(x: sx + (sW - iw) / 2, y: sy + iw * 0.062, width: iw, height: ih)
        ImageUtil.fillRounded(ctx, island, radius: ih / 2, color: UIColor(hex: "050506"))
        let lensR = ih * 0.2
        let lensCenter = CGPoint(x: island.maxX - ih * 0.52, y: island.midY)
        ctx.saveGState()
        ctx.setFillColor(UIColor(hex: "141A2B").cgColor)
        ctx.fillEllipse(in: CGRect(x: lensCenter.x - lensR, y: lensCenter.y - lensR, width: lensR * 2, height: lensR * 2))
        let glintR = lensR * 0.3
        ctx.setFillColor(UIColor(red: 120 / 255, green: 150 / 255, blue: 1, alpha: 0.5).cgColor)
        ctx.fillEllipse(in: CGRect(x: lensCenter.x - lensR * 0.22 - glintR, y: lensCenter.y - lensR * 0.22 - glintR,
                                   width: glintR * 2, height: glintR * 2))
        ctx.restoreGState()
    }

    private static func drawMac(_ ctx: CGContext, size: CGSize, source: UIImage, spec: MockupSpec) {
        let p = spec.padding
        let winW: CGFloat = 780
        let bar: CGFloat = 46
        let rx = min(30, 8 + spec.radius * 0.4)
        let aspect = source.size.height / max(1, source.size.width)
        let clamped = min(max(aspect, 0.42), 1.3)
        let cH = (winW * clamped).rounded()
        let winH = bar + cH
        let shade = spec.shadow / 100
        let rect = CGRect(x: p, y: p, width: winW, height: winH)

        ctx.saveGState()
        if shade > 0 {
            ctx.setShadow(offset: CGSize(width: 0, height: 24 * shade), blur: 56 * shade,
                          color: UIColor.black.withAlphaComponent(0.42 * shade).cgColor)
        }
        ImageUtil.fillRounded(ctx, rect, radius: rx, color: UIColor.white)
        ctx.restoreGState()

        ctx.saveGState()
        ctx.addPath(ImageUtil.roundedPath(rect, radius: rx).cgPath)
        ctx.clip()
        ctx.setFillColor(UIColor(hex: "F3F3F5").cgColor)
        ctx.fill(CGRect(x: p, y: p, width: winW, height: bar))
        ctx.setFillColor(UIColor.black.withAlphaComponent(0.08).cgColor)
        ctx.fill(CGRect(x: p, y: p + bar - 1, width: winW, height: 1))
        let dots = ["FF5F57", "FEBC2E", "28C840"]
        for (i, hex) in dots.enumerated() {
            ctx.setFillColor(UIColor(hex: hex).cgColor)
            let cx = p + 24 + CGFloat(i) * 22
            ctx.fillEllipse(in: CGRect(x: cx - 6.5, y: p + bar / 2 - 6.5, width: 13, height: 13))
        }
        ImageUtil.drawText("ShotCraft", in: ctx, x: p + winW / 2, y: p + bar / 2 + 0.5,
                           font: .systemFont(ofSize: 15, weight: .semibold), color: UIColor(hex: "8A8A8E"), align: .center)
        source.draw(in: ImageUtil.aspectFillRect(source: source.size,
                                                  in: CGRect(x: p, y: p + bar, width: winW, height: cH)))
        ctx.restoreGState()
        ImageUtil.strokeRounded(ctx, rect.insetBy(dx: 0.6, dy: 0.6), radius: rx - 0.6,
                                color: UIColor.black.withAlphaComponent(0.12), lineWidth: 1.2)
    }

    private static func drawCard(_ ctx: CGContext, size: CGSize, source: UIImage, spec: MockupSpec) {
        let p = spec.padding
        let aspect = source.size.height / max(1, source.size.width)
        let cw: CGFloat = aspect < 1 ? 640 : 600
        let ch = (cw * aspect).rounded()
        let rx = spec.radius
        let shade = spec.shadow / 100
        let rect = CGRect(x: p, y: p, width: cw, height: ch)

        ctx.saveGState()
        if shade > 0 {
            ctx.setShadow(offset: CGSize(width: 0, height: 24 * shade), blur: 54 * shade,
                          color: UIColor.black.withAlphaComponent(0.42 * shade).cgColor)
        }
        ImageUtil.fillRounded(ctx, rect, radius: rx, color: UIColor.white)
        ctx.restoreGState()

        ImageUtil.drawAspectFill(ctx, image: source, in: rect, cornerRadius: rx)
        ImageUtil.strokeRounded(ctx, rect.insetBy(dx: 0.6, dy: 0.6), radius: max(0, rx - 0.6),
                                color: UIColor.white.withAlphaComponent(0.28), lineWidth: 1.2)
    }
}
