import UIKit

/// 纯自愿的推荐图（720×960）：暗房渐变 + 四个功能 + $0.99 买断说明。
/// 只是分享时的一张海报，不挂任何解锁条件。
enum SharePosterRenderer {
    private static func c(_ hex: String, _ alpha: CGFloat = 1) -> UIColor {
        UIColor(hex: hex, alpha: alpha)
    }

    private static func serif(_ size: CGFloat, _ weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        if let descriptor = base.fontDescriptor.withDesign(.serif) {
            return UIFont(descriptor: descriptor, size: size)
        }
        return base
    }

    static func render() -> UIImage {
        let size = CGSize(width: 720, height: 960)
        let chinese = L10n.isChinese
        return ImageUtil.render(size: size, scale: 1) { ctx, _ in
            let full = CGRect(x: 0, y: 0, width: 720, height: 960)
            ImageUtil.linearGradient(ctx, rect: full, colors: [c("18110E"), c("2A140D"), c("5A1F0F")],
                                     locations: [0, 0.55, 1])
            ImageUtil.radialGlow(ctx, center: CGPoint(x: 612, y: 77), radius: 520, color: c("FF7E5F", 0.55))
            ImageUtil.radialGlow(ctx, center: CGPoint(x: 72, y: 912), radius: 460, color: c("786EFF", 0.25))

            drawPhoneWireframe(ctx)
            drawBrand(ctx)
            drawHeadline(ctx, chinese: chinese)
            drawFeatures(ctx, chinese: chinese)
            drawPricePill(ctx, chinese: chinese)
        }
    }

    private static func drawPhoneWireframe(_ ctx: CGContext) {
        ctx.saveGState()
        ctx.translateBy(x: 720 - 118, y: 960 * 0.2)
        ctx.rotate(by: 0.18)
        ctx.setStrokeColor(c("FFFFFF", 0.12).cgColor)
        ctx.setLineWidth(3)
        ctx.addPath(ImageUtil.roundedPath(CGRect(x: -130, y: -190, width: 260, height: 380), radius: 44).cgPath)
        ctx.strokePath()
        ctx.addPath(ImageUtil.roundedPath(CGRect(x: -100, y: -140, width: 200, height: 280), radius: 28).cgPath)
        ctx.strokePath()
        ctx.restoreGState()
    }

    private static func drawBrand(_ ctx: CGContext) {
        ctx.saveGState()
        ctx.setStrokeColor(c("FFFFFF", 0.9).cgColor)
        ctx.setLineWidth(3)
        ctx.strokeEllipse(in: CGRect(x: 92 - 28, y: 102 - 28, width: 56, height: 56))
        ctx.strokeEllipse(in: CGRect(x: 92 - 10, y: 102 - 10, width: 20, height: 20))
        ctx.restoreGState()
        ImageUtil.drawText("ShotCraft", in: ctx, x: 136, y: 102, font: serif(40, .semibold), color: c("FFFFFF"))
    }

    private static func drawHeadline(_ ctx: CGContext, chinese: Bool) {
        let titleFont = UIFont.systemFont(ofSize: 64, weight: .heavy)
        if chinese {
            ImageUtil.drawText("口袋里的", in: ctx, x: 64, y: 224, font: titleFont, color: c("FFFFFF"))
            ImageUtil.drawText("截图工坊", in: ctx, x: 64, y: 302, font: titleFont, color: c("FFFFFF"))
            ImageUtil.drawText("样机 · 拼接 · 标注 · 切片，四合一。", in: ctx, x: 64, y: 368,
                               font: .systemFont(ofSize: 27, weight: .medium), color: c("FFFFFF", 0.72))
        } else {
            ImageUtil.drawText("Your pocket", in: ctx, x: 64, y: 224, font: titleFont, color: c("FFFFFF"))
            ImageUtil.drawText("screenshot studio", in: ctx, x: 64, y: 302, font: titleFont, color: c("FFFFFF"))
            ImageUtil.drawText("Four studio tools · one tiny app.", in: ctx, x: 64, y: 368,
                               font: .systemFont(ofSize: 27, weight: .medium), color: c("FFFFFF", 0.72))
        }
    }

    private static func drawFeatures(_ ctx: CGContext, chinese: Bool) {
        let rows: [(String, String, String)] = chinese
            ? [("01", "样机套壳", "iPhone 16 Pro 钛金属框 / Mac 窗口 / 圆角卡片"),
               ("02", "长图拼接", "竖向横向、间距、圆角、底色自由调"),
               ("03", "隐私标注", "马赛克、黑白遮盖条、红框、防盗水印"),
               ("04", "切片工坊", "3×3 九宫格、2×2、横向三连、竖向长切")]
            : [("01", "Device mockups", "iPhone 16 Pro, Mac window & rounded card"),
               ("02", "Long-image stitch", "Vertical or horizontal · gap, radius & color"),
               ("03", "Privacy annotate", "Mosaic, cover bars, red box & watermark"),
               ("04", "Slice studio", "3×3, 2×2, 1×3 & 3×1 in one tap")]
        for (index, row) in rows.enumerated() {
            let y = 452 + CGFloat(index) * 90
            ImageUtil.fillRounded(ctx, CGRect(x: 64, y: y - 30, width: 592, height: 82), radius: 22, color: c("FFFFFF", 0.07))
            ImageUtil.drawText(row.0, in: ctx, x: 88, y: y + 10,
                               font: .monospacedSystemFont(ofSize: 24, weight: .bold), color: c("FF8E72"))
            ImageUtil.drawText(row.1, in: ctx, x: 148, y: y - 6,
                               font: .systemFont(ofSize: 28, weight: .bold), color: c("FFFFFF"))
            ImageUtil.drawText(row.2, in: ctx, x: 148, y: y + 24,
                               font: .systemFont(ofSize: 20, weight: .medium), color: c("FFFFFF", 0.62))
        }
    }

    private static func drawPricePill(_ ctx: CGContext, chinese: Bool) {
        ImageUtil.fillRounded(ctx, CGRect(x: 64, y: 960 - 168, width: 592, height: 96), radius: 30, color: c("FF7E5F"))
        let top = chinese ? "$0.99 一次买断 · 无订阅无内购" : "$0.99 one-time · no subscription"
        let bottom = chinese ? "作者 @Qgg1688 · x.com/Qgg1688" : "Made by @Qgg1688 · x.com/Qgg1688"
        ImageUtil.drawText(top, in: ctx, x: 360, y: 960 - 134,
                           font: .systemFont(ofSize: 30, weight: .heavy), color: c("20100A"), align: .center)
        ImageUtil.drawText(bottom, in: ctx, x: 360, y: 960 - 98,
                           font: .systemFont(ofSize: 20, weight: .semibold), color: c("20100A", 0.74), align: .center)
    }
}
