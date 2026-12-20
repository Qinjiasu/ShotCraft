import UIKit

enum SliceMode: String, CaseIterable, Identifiable {
    case grid3x3 = "3x3"
    case grid2x2 = "2x2"
    case row1x3 = "1x3"
    case col3x1 = "3x1"

    var id: String { rawValue }

    var cols: Int {
        switch self {
        case .grid3x3: return 3
        case .grid2x2: return 2
        case .row1x3: return 3
        case .col3x1: return 1
        }
    }

    var rows: Int {
        switch self {
        case .grid3x3: return 3
        case .grid2x2: return 2
        case .row1x3: return 1
        case .col3x1: return 3
        }
    }

    var tileCount: Int { cols * rows }

    var titleKey: String {
        switch self {
        case .grid3x3: return "3×3 Grid"
        case .grid2x2: return "2×2 Grid"
        case .row1x3: return "1×3 Side by side"
        case .col3x1: return "3×1 Stacked"
        }
    }
}

enum SliceRenderer {
    /// Slice the source image into `cols × rows` tiles (full resolution).
    static func slice(source: UIImage, mode: SliceMode) -> [UIImage] {
        let pixelSize = CGSize(width: source.size.width * source.scale, height: source.size.height * source.scale)
        let w = pixelSize.width
        let h = pixelSize.height
        var tiles: [UIImage] = []
        for r in 0..<mode.rows {
            for c in 0..<mode.cols {
                let x0 = (CGFloat(c) * w / CGFloat(mode.cols)).rounded()
                let x1 = (CGFloat(c + 1) * w / CGFloat(mode.cols)).rounded()
                let y0 = (CGFloat(r) * h / CGFloat(mode.rows)).rounded()
                let y1 = (CGFloat(r + 1) * h / CGFloat(mode.rows)).rounded()
                let rect = CGRect(x: x0, y: y0, width: max(1, x1 - x0), height: max(1, y1 - y0))
                if let tile = ImageUtil.crop(source, to: rect) {
                    tiles.append(tile)
                }
            }
        }
        return tiles
    }

    /// One tile's pixel size (for the "W×H → w×h" readout).
    static func tileSize(source: CGSize, mode: SliceMode) -> CGSize {
        CGSize(width: (source.width / CGFloat(mode.cols)).rounded(),
               height: (source.height / CGFloat(mode.rows)).rounded())
    }

    /// Preview with dashed cut guides.
    static func preview(source: UIImage, mode: SliceMode, longSide: CGFloat = 1400) -> UIImage {
        let size = CGSize(width: source.size.width * source.scale, height: source.size.height * source.scale)
        let scale = min(1, longSide / max(1, max(size.width, size.height)))
        return ImageUtil.render(size: size, scale: scale) { ctx, canvas in
            source.draw(in: CGRect(origin: .zero, size: canvas))
            let w = canvas.width
            let h = canvas.height
            ctx.saveGState()
            let dash = max(8, w / 46)
            let gap = max(6, w / 64)
            ctx.setLineDash(phase: 0, lengths: [dash, gap])

            ctx.setStrokeColor(UIColor.black.withAlphaComponent(0.55).cgColor)
            ctx.setLineWidth(max(3, w / 200))
            strokeGuides(ctx, w: w, h: h, mode: mode)

            ctx.setLineDash(phase: 0, lengths: [dash * 0.62, gap * 0.62])
            ctx.setStrokeColor(UIColor.white.cgColor)
            ctx.setLineWidth(max(1.4, w / 420))
            strokeGuides(ctx, w: w, h: h, mode: mode)
            ctx.restoreGState()
        }
    }

    private static func strokeGuides(_ ctx: CGContext, w: CGFloat, h: CGFloat, mode: SliceMode) {
        if mode.cols > 1 {
            for i in 1..<mode.cols {
                let x = (w * CGFloat(i) / CGFloat(mode.cols)).rounded() + 0.5
                ctx.move(to: CGPoint(x: x, y: 0))
                ctx.addLine(to: CGPoint(x: x, y: h))
            }
        }
        if mode.rows > 1 {
            for j in 1..<mode.rows {
                let y = (h * CGFloat(j) / CGFloat(mode.rows)).rounded() + 0.5
                ctx.move(to: CGPoint(x: 0, y: y))
                ctx.addLine(to: CGPoint(x: w, y: y))
            }
        }
        ctx.strokePath()
    }
}
