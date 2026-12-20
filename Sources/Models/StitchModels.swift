import UIKit

enum StitchDirection: String, CaseIterable, Identifiable {
    case vertical
    case horizontal

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .vertical: return "Vertical"
        case .horizontal: return "Horizontal"
        }
    }
}

struct StitchSolid: Identifiable {
    let id: String
    let nameKey: String
    let isLight: Bool
}

enum StitchCatalog {
    /// 免费版最多拼 3 张；Pro 不限张数。
    static let freeLimit = 3
    static let defaultBackground = "FFFFFF"

    static let solids: [StitchSolid] = [
        StitchSolid(id: "FFFFFF", nameKey: "White", isLight: true),
        StitchSolid(id: "0B0B0F", nameKey: "Black", isLight: false),
        StitchSolid(id: "F2F3F7", nameKey: "Fog gray", isLight: true),
        StitchSolid(id: "F5EFE6", nameKey: "Warm sand", isLight: true),
        StitchSolid(id: "172554", nameKey: "Navy", isLight: false),
        StitchSolid(id: "C8431F", nameKey: "Vermilion", isLight: false)
    ]
}

struct StitchItem: Identifiable {
    let id: Int
    let image: UIImage
    let name: String
}

extension StitchItem: Equatable {
    static func == (lhs: StitchItem, rhs: StitchItem) -> Bool {
        lhs.id == rhs.id
    }
}

struct StitchSpec: Equatable {
    var direction: StitchDirection = .vertical
    var gap: CGFloat = 12
    var backgroundHex: String = StitchCatalog.defaultBackground
    var radius: CGFloat = 16
}

enum StitchRenderer {
    struct Layout {
        let width: CGFloat
        let height: CGFloat
        let rects: [CGRect]
    }

    /// Port of the Mini-App layout: equal widths (vertical) or equal heights (horizontal),
    /// with a cap on the longest side (16000 px) and total area (24 MP).
    static func layout(sizes: [CGSize], spec: StitchSpec) -> Layout {
        guard !sizes.isEmpty else { return Layout(width: 1, height: 1, rects: []) }
        var rects: [CGRect] = []
        var width: CGFloat = 1
        var height: CGFloat = 1
        if spec.direction == .vertical {
            let targetW = sizes.map { $0.width }.max() ?? 1
            var y: CGFloat = 0
            for size in sizes {
                let h = (size.height * targetW / max(1, size.width)).rounded()
                rects.append(CGRect(x: 0, y: y, width: targetW, height: h))
                y += h + spec.gap
            }
            width = targetW
            height = max(1, y - spec.gap)
        } else {
            let targetH = sizes.map { $0.height }.max() ?? 1
            var x: CGFloat = 0
            for size in sizes {
                let w = (size.width * targetH / max(1, size.height)).rounded()
                rects.append(CGRect(x: x, y: 0, width: w, height: targetH))
                x += w + spec.gap
            }
            width = max(1, x - spec.gap)
            height = targetH
        }

        var fit: CGFloat = 1
        let maxDim: CGFloat = 16000
        let maxArea: CGFloat = 24_000_000
        if max(width, height) > maxDim {
            fit = min(fit, maxDim / max(width, height))
        }
        if width * height * fit * fit > maxArea {
            fit = min(fit, sqrt(maxArea / (width * height)))
        }
        if fit < 1 {
            let scaled = rects.map { CGRect(x: $0.minX * fit, y: $0.minY * fit, width: $0.width * fit, height: $0.height * fit) }
            return Layout(width: max(1, (width * fit).rounded()), height: max(1, (height * fit).rounded()), rects: scaled)
        }
        return Layout(width: width, height: height, rects: rects)
    }

    /// Logical canvas size for the preview / export.
    static func canvasSize(items: [UIImage], spec: StitchSpec) -> CGSize {
        let layout = layout(sizes: items.map { $0.size }, spec: spec)
        return CGSize(width: layout.width, height: layout.height)
    }

    /// Render the stitched image. `export` keeps full resolution; otherwise the preview is capped
    /// at a comfortable on-screen size (long side ≤ 1400, or width ≤ 900 for very long vertical strips).
    static func render(items: [UIImage], spec: StitchSpec, export: Bool = false) -> UIImage? {
        guard !items.isEmpty else { return nil }
        let layout = layout(sizes: items.map { $0.size }, spec: spec)
        let size = CGSize(width: layout.width, height: layout.height)
        var previewScale: CGFloat = 1
        if !export {
            if spec.direction == .vertical && layout.height / layout.width > 2.2 {
                previewScale = min(1, 900 / layout.width, 3600 / layout.height)
            } else {
                previewScale = min(1, 1400 / max(layout.width, layout.height))
            }
        }
        return ImageUtil.render(size: size, scale: previewScale) { ctx, _ in
            let full = CGRect(origin: .zero, size: size)
            ctx.saveGState()
            ctx.setFillColor(UIColor(hex: spec.backgroundHex).cgColor)
            ctx.fill(full)
            ctx.restoreGState()
            for (index, item) in items.enumerated() where index < layout.rects.count {
                let rect = layout.rects[index]
                ctx.saveGState()
                ctx.addPath(ImageUtil.roundedPath(rect, radius: spec.radius).cgPath)
                ctx.clip()
                item.image.draw(in: rect)
                ctx.restoreGState()
            }
        }
    }
}
