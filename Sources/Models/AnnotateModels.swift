import CoreImage
import UIKit

enum AnnTool: String, CaseIterable, Identifiable {
    case mosaic
    case black
    case white
    case redbox
    case pen

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .mosaic: return "Mosaic"
        case .black: return "Black bar"
        case .white: return "White bar"
        case .redbox: return "Red box"
        case .pen: return "Highlighter"
        }
    }

    var symbol: String {
        switch self {
        case .mosaic: return "square.grid.3x3.fill"
        case .black: return "rectangle.fill"
        case .white: return "rectangle"
        case .redbox: return "viewfinder"
        case .pen: return "highlighter"
        }
    }
}

/// One mark drawn on the image. Rect coordinates and points are in the source image's pixel space.
struct AnnOp: Identifiable, Equatable {
    let id = UUID()
    let tool: AnnTool
    var rect: CGRect = .zero
    var points: [CGPoint] = []
}

struct WatermarkSettings: Equatable {
    var isOn: Bool = false
    var text: String = "@Qgg1688"
    var opacity: CGFloat = 22   // 5...60 percent
    var density: Int = 3        // 1...5

    var displayText: String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "@Qgg1688" : trimmed
    }

    var densityName: String {
        switch max(1, min(5, density)) {
        case 1: return L10n.t("Sparse")
        case 2: return L10n.t("Light")
        case 4: return L10n.t("Dense")
        case 5: return L10n.t("Tight")
        default: return L10n.t("Medium")
        }
    }
}

enum AnnotateRenderer {
    private static let ciContext = CIContext(options: nil)

    /// Render the source image with all marks and the optional diagonal watermark.
    /// Pass `previewLongSide` to cap the output size while drawing; nil exports at full resolution.
    static func render(source: UIImage, ops: [AnnOp], watermark: WatermarkSettings,
                       previewLongSide: CGFloat? = nil) -> UIImage {
        let pixelSize = CGSize(width: source.size.width * source.scale, height: source.size.height * source.scale)
        var scale: CGFloat = 1
        if let cap = previewLongSide {
            scale = min(1, cap / max(1, max(pixelSize.width, pixelSize.height)))
        }
        return ImageUtil.render(size: pixelSize, scale: scale) { ctx, size in
            source.draw(in: CGRect(origin: .zero, size: size))
            for op in ops {
                draw(op: op, ctx: ctx, source: source, size: size)
            }
            if watermark.isOn {
                drawWatermark(ctx, size: size, settings: watermark)
            }
        }
    }

    static func draw(op: AnnOp, ctx: CGContext, source: UIImage, size: CGSize) {
        switch op.tool {
        case .mosaic:
            drawMosaic(ctx, source: source, rect: op.rect)
        case .black:
            ctx.saveGState()
            ctx.setFillColor(UIColor(hex: "0B0B0F").cgColor)
            ctx.fill(op.rect)
            ctx.restoreGState()
        case .white:
            ctx.saveGState()
            ctx.setFillColor(UIColor.white.cgColor)
            ctx.fill(op.rect)
            ctx.restoreGState()
        case .redbox:
            let lw = max(4, size.width / 170)
            let inset = lw / 2
            let rect = CGRect(x: op.rect.minX + inset, y: op.rect.minY + inset,
                              width: max(0, op.rect.width - lw), height: max(0, op.rect.height - lw))
            ctx.saveGState()
            ctx.setLineWidth(lw)
            ctx.setStrokeColor(UIColor(hex: "FF2D55").cgColor)
            ctx.setFillColor(UIColor(hex: "FF2D55", alpha: 0.10).cgColor)
            ctx.setLineJoin(.round)
            let path = UIBezierPath(rect: rect)
            ctx.addPath(path.cgPath)
            ctx.drawPath(using: .fillStroke)
            ctx.restoreGState()
        case .pen:
            drawPen(ctx, points: op.points, size: size)
        }
    }

    private static func drawPen(_ ctx: CGContext, points: [CGPoint], size: CGSize) {
        guard let first = points.first else { return }
        let lineWidth = max(16, size.width / 24)
        ctx.saveGState()
        ctx.setAlpha(0.42)
        ctx.setStrokeColor(UIColor(hex: "FFE53A").cgColor)
        ctx.setFillColor(UIColor(hex: "FFE53A").cgColor)
        ctx.setLineWidth(lineWidth)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        if points.count == 1 {
            ctx.fillEllipse(in: CGRect(x: first.x - lineWidth / 2, y: first.y - lineWidth / 2,
                                       width: lineWidth, height: lineWidth))
        } else {
            ctx.move(to: first)
            if points.count > 2 {
                for i in 1..<(points.count - 1) {
                    let mid = CGPoint(x: (points[i].x + points[i + 1].x) / 2,
                                      y: (points[i].y + points[i + 1].y) / 2)
                    ctx.addQuadCurve(to: mid, control: points[i])
                }
            }
            if let last = points.last {
                ctx.addLine(to: last)
            }
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    /// Real pixelation via `CIFilter.pixellate` on the selected region of the source image.
    private static func drawMosaic(_ ctx: CGContext, source: UIImage, rect: CGRect) {
        guard let cg = source.cgImage else { return }
        let bounds = CGRect(x: 0, y: 0, width: cg.width, height: cg.height)
        let r = rect.integral.intersection(bounds)
        guard r.width >= 2, r.height >= 2 else { return }

        let cell = max(8, (CGFloat(cg.width) / 64).rounded(), ceil(max(r.width, r.height) / 70))
        let ciRect = CGRect(x: r.minX, y: CGFloat(cg.height) - r.maxY, width: r.width, height: r.height)

        let input = CIImage(cgImage: cg)
        let cropped = input.clampedToExtent().cropped(to: ciRect)
        guard let filter = CIFilter(name: "CIPixellate") else { return }
        filter.setValue(cropped, forKey: kCIInputImageKey)
        filter.setValue(CIVector(x: ciRect.midX, y: ciRect.midY), forKey: kCIInputCenterKey)
        filter.setValue(cell, forKey: kCIInputScaleKey)
        guard let output = filter.outputImage?.cropped(to: ciRect),
              let outCG = ciContext.createCGImage(output, from: ciRect) else { return }
        UIImage(cgImage: outCG, scale: 1, orientation: .up).draw(in: r)
    }

    /// Diagonal full-image anti-theft watermark (default @Qgg1688).
    static func drawWatermark(_ ctx: CGContext, size: CGSize, settings: WatermarkSettings) {
        let text = settings.displayText
        let density = max(1, min(5, settings.density))
        let kTable: [CGFloat] = [0, 10, 7, 5, 3.6, 2.6]
        let k = kTable[density]
        var fontSize = max(16, (size.width / 24).rounded())
        var trialFont = UIFont.systemFont(ofSize: fontSize, weight: .heavy)
        let trialAttrs: [NSAttributedString.Key: Any] = [.font: trialFont]
        let trialWidth = (text as NSString).size(withAttributes: trialAttrs).width
        let stepX = fontSize * k
        if trialWidth > stepX * 0.88 && trialWidth > 0 {
            let smaller = max(12, floor(fontSize * stepX * 0.88 / trialWidth))
            if smaller < fontSize {
                fontSize = smaller
                trialFont = UIFont.systemFont(ofSize: fontSize, weight: .heavy)
            }
        }
        let alpha = max(0.05, min(0.60, settings.opacity / 100))
        let attrs: [NSAttributedString.Key: Any] = [
            .font: trialFont,
            .foregroundColor: UIColor.white.withAlphaComponent(alpha)
        ]
        let step = fontSize * k
        let stepY = max(fontSize * k * 0.62, fontSize * 1.3)
        let diagonal = sqrt(size.width * size.width + size.height * size.height)

        ctx.saveGState()
        ctx.translateBy(x: size.width / 2, y: size.height / 2)
        ctx.rotate(by: -CGFloat.pi / 6)
        ctx.setShadow(offset: CGSize(width: 0, height: 1), blur: max(1, fontSize * 0.07),
                      color: UIColor.black.withAlphaComponent(min(0.55, alpha * 1.5)).cgColor)

        let string = text as NSString
        let textSize = string.size(withAttributes: attrs)
        var row = 0
        var y = -diagonal / 2
        while y <= diagonal / 2 + stepY {
            let offset = row % 2 == 1 ? step / 2 : 0
            var x = -diagonal / 2 - step
            while x <= diagonal / 2 + step {
                string.draw(at: CGPoint(x: x + offset - textSize.width / 2, y: y - textSize.height / 2),
                            withAttributes: attrs)
                x += step
            }
            y += stepY
            row += 1
        }
        ctx.restoreGState()
    }
}
