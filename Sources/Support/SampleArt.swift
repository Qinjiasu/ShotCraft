import UIKit

/// 内置的 3 张代码绘制示例图（音乐 / 天气 / 订单），750×1624，打开首屏即可直接预览。
enum SampleArt {
    static let size = CGSize(width: 750, height: 1624)

    static let music: UIImage = makeMusic()
    static let weather: UIImage = makeWeather()
    static let order: UIImage = makeOrder()

    static func image(_ index: Int) -> UIImage {
        switch index {
        case 0: return music
        case 1: return weather
        default: return order
        }
    }

    // MARK: - Palette helpers

    private static func c(_ hex: String, _ alpha: CGFloat = 1) -> UIColor {
        UIColor(hex: hex, alpha: alpha)
    }

    // MARK: - Status bar & home indicator

    private static func drawStatusBar(_ ctx: CGContext, dark: Bool) {
        let ink = dark ? c("0B2A5B") : c("FFFFFF")
        ImageUtil.drawText("9:41", in: ctx, x: 48, y: 52,
                           font: .systemFont(ofSize: 27, weight: .bold), color: ink, align: .left)
        for i in 0..<4 {
            let h: CGFloat = 6 + CGFloat(i) * 5
            let bar = CGRect(x: 560 + CGFloat(i) * 9, y: 66 - h, width: 5, height: h)
            ImageUtil.fillRounded(ctx, bar, radius: 1.5, color: ink)
        }
        ctx.saveGState()
        ctx.setStrokeColor(ink.cgColor)
        ctx.setLineWidth(4)
        ctx.setLineCap(.round)
        for r in 0..<3 {
            let radius: CGFloat = 6 + CGFloat(r) * 8
            ctx.addArc(center: CGPoint(x: 620, y: 66), radius: radius,
                       startAngle: -CGFloat.pi * 0.75, endAngle: -CGFloat.pi * 0.25, clockwise: false)
            ctx.strokePath()
        }
        ctx.restoreGState()
        ImageUtil.strokeRounded(ctx, CGRect(x: 652, y: 44, width: 46, height: 22), radius: 7,
                                color: ink.withAlphaComponent(0.55), lineWidth: 2.5)
        ImageUtil.fillRounded(ctx, CGRect(x: 655, y: 47, width: 32, height: 16), radius: 4, color: ink)
        ImageUtil.fillRounded(ctx, CGRect(x: 700, y: 51, width: 4, height: 8), radius: 2, color: ink)
    }

    private static func drawHomeIndicator(_ ctx: CGContext, dark: Bool) {
        let color = dark ? c("0B2A5B", 0.45) : c("FFFFFF", 0.55)
        ImageUtil.fillRounded(ctx, CGRect(x: 265, y: 1590, width: 220, height: 8), radius: 4, color: color)
    }

    // MARK: - Sample 1 · Music

    private static func makeMusic() -> UIImage {
        ImageUtil.render(size: size, scale: 1) { ctx, _ in
            drawMusicBackground(ctx)
            drawStatusBar(ctx, dark: false)
            ImageUtil.drawText("NOW PLAYING", in: ctx, x: 375, y: 120,
                               font: .systemFont(ofSize: 22, weight: .semibold), color: c("FFFFFF", 0.72), align: .center)
            drawMusicAlbumArt(ctx)
            drawMusicTrackInfo(ctx)
            drawMusicProgress(ctx)
            drawMusicControls(ctx)
            drawMusicUpNext(ctx)
            drawHomeIndicator(ctx, dark: false)
        }
    }

    private static func drawMusicBackground(_ ctx: CGContext) {
        let full = CGRect(x: 0, y: 0, width: 750, height: 1624)
        ImageUtil.linearGradient(ctx, rect: full, colors: [c("1A0F38"), c("39206E"), c("7A2E8E")],
                                 locations: [0, 0.42, 1])
        ImageUtil.radialGlow(ctx, center: CGPoint(x: 600, y: 190), radius: 620, color: c("FF6EA0", 0.35))
        ImageUtil.radialGlow(ctx, center: CGPoint(x: 80, y: 1170), radius: 560, color: c("5A6EFF", 0.32))
    }

    private static func drawMusicAlbumArt(_ ctx: CGContext) {
        let ax: CGFloat = 84, ay: CGFloat = 176, aw: CGFloat = 582, ah: CGFloat = 582
        let artRect = CGRect(x: ax, y: ay, width: aw, height: ah)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: 26), blur: 50, color: c("000000", 0.45).cgColor)
        ImageUtil.fillRounded(ctx, artRect, radius: 40, color: c("FF8A4C"))
        ctx.restoreGState()

        ctx.saveGState()
        ctx.addPath(ImageUtil.roundedPath(artRect, radius: 40).cgPath)
        ctx.clip()
        ImageUtil.linearGradient(ctx, rect: artRect,
                                 colors: [c("FFB257"), c("FF6B6B"), c("B44BFF"), c("2B1B6B")],
                                 locations: [0, 0.35, 0.68, 1])

        // 落日
        let sunCenter = CGPoint(x: ax + aw * 0.62, y: ay + ah * 0.42)
        let sunRect = CGRect(x: sunCenter.x - 118, y: sunCenter.y - 118, width: 236, height: 236)
        ctx.saveGState()
        ctx.addEllipse(in: sunRect)
        ctx.clip()
        ImageUtil.linearGradient(ctx, from: CGPoint(x: 0, y: sunRect.minY), to: CGPoint(x: 0, y: sunRect.maxY),
                                 rect: sunRect, colors: [c("FFE07A"), c("FF7E5F")], locations: [0, 1])
        ctx.restoreGState()

        // 小山
        let hill = UIBezierPath()
        hill.move(to: CGPoint(x: ax, y: ay + ah * 0.66))
        hill.addLine(to: CGPoint(x: ax + aw * 0.18, y: ay + ah * 0.48))
        hill.addLine(to: CGPoint(x: ax + aw * 0.36, y: ay + ah * 0.64))
        hill.addLine(to: CGPoint(x: ax + aw * 0.55, y: ay + ah * 0.44))
        hill.addLine(to: CGPoint(x: ax + aw * 0.78, y: ay + ah * 0.66))
        hill.addLine(to: CGPoint(x: ax + aw, y: ay + ah * 0.52))
        hill.addLine(to: CGPoint(x: ax + aw, y: ay + ah))
        hill.addLine(to: CGPoint(x: ax, y: ay + ah))
        hill.close()
        ctx.setFillColor(c("221050").cgColor)
        ctx.addPath(hill.cgPath)
        ctx.fillPath()

        // 水面的光
        ctx.saveGState()
        ctx.setStrokeColor(c("FFDC96", 0.35).cgColor)
        ctx.setLineWidth(6)
        ctx.setLineCap(.round)
        for k in 0..<4 {
            let y = ay + ah * 0.76 + CGFloat(k) * 22
            ctx.move(to: CGPoint(x: ax + aw * 0.30 + CGFloat(k) * 14, y: y))
            ctx.addLine(to: CGPoint(x: ax + aw * 0.62 - CGFloat(k) * 10, y: y))
            ctx.strokePath()
        }
        ctx.restoreGState()
        ctx.restoreGState()
    }

    private static func drawMusicTrackInfo(_ ctx: CGContext) {
        ImageUtil.drawText("Midnight Drive", in: ctx, x: 86, y: 832,
                           font: .systemFont(ofSize: 42, weight: .heavy), color: c("FFFFFF"))
        ImageUtil.drawText("Neon Coast · Night Mix", in: ctx, x: 86, y: 884,
                           font: .systemFont(ofSize: 25, weight: .medium), color: c("FFFFFF", 0.66))
        let heartCenter = CGPoint(x: 650, y: 852)
        ctx.saveGState()
        ctx.setFillColor(c("FFFFFF", 0.12).cgColor)
        ctx.fillEllipse(in: CGRect(x: heartCenter.x - 30, y: heartCenter.y - 30, width: 60, height: 60))
        ctx.restoreGState()
        ImageUtil.drawText("♥", in: ctx, x: heartCenter.x, y: heartCenter.y,
                           font: .systemFont(ofSize: 28), color: c("FF6B9E"), align: .center)
    }

    private static func drawMusicProgress(_ ctx: CGContext) {
        let px: CGFloat = 86, py: CGFloat = 958, pw: CGFloat = 578
        ImageUtil.fillRounded(ctx, CGRect(x: px, y: py, width: pw, height: 8), radius: 4, color: c("FFFFFF", 0.20))
        let progress = pw * 0.62
        ImageUtil.fillRounded(ctx, CGRect(x: px, y: py, width: progress, height: 8), radius: 4, color: c("FFFFFF"))
        ctx.saveGState()
        ctx.setFillColor(c("FFFFFF").cgColor)
        ctx.fillEllipse(in: CGRect(x: px + progress - 13, y: py - 9, width: 26, height: 26))
        ctx.restoreGState()
        ImageUtil.drawText("2:34", in: ctx, x: px, y: py + 44,
                           font: .systemFont(ofSize: 21, weight: .medium), color: c("FFFFFF", 0.62))
        ImageUtil.drawText("4:05", in: ctx, x: px + pw, y: py + 44,
                           font: .systemFont(ofSize: 21, weight: .medium), color: c("FFFFFF", 0.62), align: .right)
    }

    private static func drawMusicControls(_ ctx: CGContext) {
        let cy: CGFloat = 1110
        let white = c("FFFFFF")
        let soft = c("FFFFFF", 0.72)

        // shuffle
        ctx.saveGState()
        ctx.setStrokeColor(soft.cgColor)
        ctx.setLineWidth(4)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.move(to: CGPoint(x: 112, y: cy - 10)); ctx.addLine(to: CGPoint(x: 150, y: cy + 10)); ctx.strokePath()
        ctx.move(to: CGPoint(x: 150, y: cy - 10)); ctx.addLine(to: CGPoint(x: 112, y: cy + 10)); ctx.strokePath()
        ctx.move(to: CGPoint(x: 142, y: cy + 2)); ctx.addLine(to: CGPoint(x: 152, y: cy + 10)); ctx.addLine(to: CGPoint(x: 140, y: cy + 12)); ctx.strokePath()
        ctx.restoreGState()

        // previous
        ctx.saveGState()
        ctx.setFillColor(white.cgColor)
        ctx.move(to: CGPoint(x: 268, y: cy - 22)); ctx.addLine(to: CGPoint(x: 240, y: cy)); ctx.addLine(to: CGPoint(x: 268, y: cy + 22)); ctx.closePath(); ctx.fillPath()
        ctx.fill(CGRect(x: 228, y: cy - 22, width: 9, height: 44))
        ctx.restoreGState()

        // play
        ctx.saveGState()
        ctx.setFillColor(white.cgColor)
        ctx.fillEllipse(in: CGRect(x: 375 - 66, y: cy - 66, width: 132, height: 132))
        ctx.setFillColor(c("2A165E").cgColor)
        ctx.move(to: CGPoint(x: 375 - 16, y: cy - 28)); ctx.addLine(to: CGPoint(x: 375 + 30, y: cy)); ctx.addLine(to: CGPoint(x: 375 - 16, y: cy + 28)); ctx.closePath(); ctx.fillPath()
        ctx.restoreGState()

        // next
        ctx.saveGState()
        ctx.setFillColor(white.cgColor)
        ctx.move(to: CGPoint(x: 482, y: cy - 22)); ctx.addLine(to: CGPoint(x: 510, y: cy)); ctx.addLine(to: CGPoint(x: 482, y: cy + 22)); ctx.closePath(); ctx.fillPath()
        ctx.fill(CGRect(x: 513, y: cy - 22, width: 9, height: 44))
        ctx.restoreGState()

        // repeat
        ctx.saveGState()
        ctx.setStrokeColor(soft.cgColor)
        ctx.setLineWidth(4)
        ctx.setLineCap(.round)
        ctx.addArc(center: CGPoint(x: 750 - 138, y: cy), radius: 18,
                   startAngle: CGFloat.pi * 0.25, endAngle: CGFloat.pi * 1.75, clockwise: false)
        ctx.strokePath()
        ctx.move(to: CGPoint(x: 750 - 124, y: cy - 22)); ctx.addLine(to: CGPoint(x: 750 - 116, y: cy - 12)); ctx.addLine(to: CGPoint(x: 750 - 128, y: cy - 8)); ctx.strokePath()
        ctx.restoreGState()
    }

    private static func drawMusicUpNext(_ ctx: CGContext) {
        let ux: CGFloat = 60, uy: CGFloat = 1262, uw: CGFloat = 630, uh: CGFloat = 138
        let card = CGRect(x: ux, y: uy, width: uw, height: uh)
        ImageUtil.fillRounded(ctx, card, radius: 32, color: c("FFFFFF", 0.10))
        ImageUtil.strokeRounded(ctx, card, radius: 32, color: c("FFFFFF", 0.16), lineWidth: 2)
        let thumb = CGRect(x: ux + 22, y: uy + 24, width: 90, height: 90)
        ctx.saveGState()
        ctx.addPath(ImageUtil.roundedPath(thumb, radius: 22).cgPath)
        ctx.clip()
        ImageUtil.linearGradient(ctx, rect: thumb, colors: [c("5EE7FF"), c("5B6CFF")], locations: [0, 1])
        ctx.restoreGState()
        ImageUtil.drawText("UP NEXT", in: ctx, x: ux + 134, y: uy + 50,
                           font: .systemFont(ofSize: 19, weight: .bold), color: c("FFFFFF", 0.58))
        ImageUtil.drawText("Golden Hour", in: ctx, x: ux + 134, y: uy + 84,
                           font: .systemFont(ofSize: 27, weight: .bold), color: c("FFFFFF"))
        ImageUtil.drawText("Nova Lane · 3:48", in: ctx, x: ux + 134, y: uy + 114,
                           font: .systemFont(ofSize: 21, weight: .medium), color: c("FFFFFF", 0.62))
    }

    // MARK: - Sample 2 · Weather

    private static func makeWeather() -> UIImage {
        ImageUtil.render(size: size, scale: 1) { ctx, _ in
            drawWeatherBackground(ctx)
            drawStatusBar(ctx, dark: true)
            drawWeatherHero(ctx)
            drawWeatherHourly(ctx)
            drawWeatherDaily(ctx)
            drawWeatherMiniCards(ctx)
            drawHomeIndicator(ctx, dark: true)
        }
    }

    private static func drawWeatherBackground(_ ctx: CGContext) {
        let full = CGRect(x: 0, y: 0, width: 750, height: 1624)
        ImageUtil.linearGradient(ctx, from: CGPoint(x: 0, y: 0), to: CGPoint(x: 0, y: 1624), rect: full,
                                 colors: [c("3D8BFF"), c("78B8FF"), c("BFE1FF"), c("E9F5FF")],
                                 locations: [0, 0.38, 0.72, 1])
        ImageUtil.radialGlow(ctx, center: CGPoint(x: 630, y: 150), radius: 320, color: c("FFF0AA", 0.95))

        // 太阳
        let sunRect = CGRect(x: 750 - 125 - 78, y: 160 - 78, width: 156, height: 156)
        ctx.saveGState()
        ctx.addEllipse(in: sunRect)
        ctx.clip()
        ImageUtil.linearGradient(ctx, from: CGPoint(x: 0, y: sunRect.minY), to: CGPoint(x: 0, y: sunRect.maxY),
                                 rect: sunRect, colors: [c("FFF3B0"), c("FFC84A")], locations: [0, 1])
        ctx.restoreGState()

        // 云
        ctx.saveGState()
        ctx.setFillColor(c("FFFFFF", 0.92).cgColor)
        let clouds: [(CGFloat, CGFloat, CGFloat)] = [(750 - 235, 245, 52), (750 - 170, 232, 64), (750 - 100, 252, 46)]
        for cloud in clouds {
            ctx.fillEllipse(in: CGRect(x: cloud.0 - cloud.2, y: cloud.1 - cloud.2, width: cloud.2 * 2, height: cloud.2 * 2))
        }
        ctx.restoreGState()
        ImageUtil.fillRounded(ctx, CGRect(x: 750 - 285, y: 240, width: 180, height: 56), radius: 28, color: c("FFFFFF", 0.92))
    }

    private static func drawWeatherHero(_ ctx: CGContext) {
        let ink = c("0B2A5B")
        ImageUtil.drawText("Shanghai", in: ctx, x: 52, y: 160,
                           font: .systemFont(ofSize: 42, weight: .bold), color: ink)
        ImageUtil.drawText("Xuhui · Partly Cloudy", in: ctx, x: 52, y: 204,
                           font: .systemFont(ofSize: 24, weight: .medium), color: ink.withAlphaComponent(0.66))
        ImageUtil.drawText("24°", in: ctx, x: 42, y: 370,
                           font: .systemFont(ofSize: 170, weight: .heavy), color: ink)
        ImageUtil.drawText("H:27°   L:18°", in: ctx, x: 56, y: 492,
                           font: .systemFont(ofSize: 26, weight: .semibold), color: ink.withAlphaComponent(0.70))
        ImageUtil.fillRounded(ctx, CGRect(x: 512, y: 474, width: 190, height: 46), radius: 23, color: c("FFFFFF", 0.45))
        ImageUtil.drawText("Feels 26°", in: ctx, x: 607, y: 497,
                           font: .systemFont(ofSize: 21, weight: .semibold), color: ink, align: .center)
    }

    private static func drawWeatherHourly(_ ctx: CGContext) {
        let ink = c("0B2A5B")
        let card = CGRect(x: 40, y: 560, width: 670, height: 178)
        ImageUtil.fillRounded(ctx, card, radius: 36, color: c("FFFFFF", 0.72))
        ImageUtil.strokeRounded(ctx, card, radius: 36, color: c("FFFFFF", 0.90), lineWidth: 2)
        let hours = ["Now", "14", "15", "16", "17", "18", "19"]
        let temps = ["24°", "25°", "26°", "26°", "25°", "23°", "22°"]
        for i in 0..<hours.count {
            let cx = 40 + 58 + CGFloat(i) * 92
            ImageUtil.drawText(hours[i], in: ctx, x: cx, y: 560 + 42,
                               font: .systemFont(ofSize: 21, weight: .semibold), color: ink.withAlphaComponent(0.62), align: .center)
            let dot = CGRect(x: cx - 15, y: 560 + 88 - 15, width: 30, height: 30)
            ctx.saveGState()
            ctx.setFillColor((i < 4 ? c("FFB52E") : c("FFD56B")).cgColor)
            ctx.fillEllipse(in: dot)
            ctx.restoreGState()
            ImageUtil.drawText(temps[i], in: ctx, x: cx, y: 560 + 140,
                               font: .systemFont(ofSize: 25, weight: .bold), color: ink, align: .center)
        }
    }

    private static func drawWeatherDaily(_ ctx: CGContext) {
        let ink = c("0B2A5B")
        let card = CGRect(x: 40, y: 768, width: 670, height: 540)
        ImageUtil.fillRounded(ctx, card, radius: 40, color: c("FFFFFF", 0.82))
        ImageUtil.strokeRounded(ctx, card, radius: 40, color: c("FFFFFF", 0.90), lineWidth: 2)
        let days = ["Today", "Mon", "Tue", "Wed", "Thu", "Fri"]
        let lows: [CGFloat] = [18, 17, 19, 20, 19, 18]
        let highs: [CGFloat] = [27, 26, 28, 29, 27, 25]
        let minT: CGFloat = 15, maxT: CGFloat = 31
        for d in 0..<days.count {
            let ry = 768 + 58 + CGFloat(d) * 84
            ImageUtil.drawText(days[d], in: ctx, x: 74, y: ry,
                               font: .systemFont(ofSize: 26, weight: d == 0 ? .bold : .medium), color: ink)
            ctx.saveGState()
            ctx.setFillColor(c("FFB52E").cgColor)
            ctx.fillEllipse(in: CGRect(x: 40 + 178 - 13, y: ry - 13, width: 26, height: 26))
            ctx.restoreGState()
            if d == 1 || d == 4 {
                ctx.saveGState()
                ctx.setFillColor(c("FFFFFF", 0.95).cgColor)
                ctx.fillEllipse(in: CGRect(x: 40 + 192 - 12, y: ry + 6 - 12, width: 24, height: 24))
                ctx.restoreGState()
            }
            let trackX: CGFloat = 40 + 250
            let trackW: CGFloat = 250
            ImageUtil.fillRounded(ctx, CGRect(x: trackX, y: ry - 7, width: trackW, height: 14), radius: 7, color: ink.withAlphaComponent(0.12))
            let b0 = (lows[d] - minT) / (maxT - minT)
            let b1 = (highs[d] - minT) / (maxT - minT)
            let barRect = CGRect(x: trackX + trackW * b0, y: ry - 7,
                                 width: max(14, trackW * (b1 - b0)), height: 14)
            ctx.saveGState()
            ctx.addPath(ImageUtil.roundedPath(barRect, radius: 7).cgPath)
            ctx.clip()
            ImageUtil.linearGradient(ctx, from: CGPoint(x: trackX, y: 0), to: CGPoint(x: trackX + trackW, y: 0),
                                     rect: barRect, colors: [c("5BC0FF"), c("FFB52E")], locations: [0, 1])
            ctx.restoreGState()
            ImageUtil.drawText("\(Int(lows[d]))°", in: ctx, x: 40 + 566, y: ry,
                               font: .systemFont(ofSize: 24, weight: .semibold), color: ink.withAlphaComponent(0.55))
            ImageUtil.drawText("\(Int(highs[d]))°", in: ctx, x: 40 + 628, y: ry,
                               font: .systemFont(ofSize: 24, weight: .semibold), color: ink)
        }
    }

    private static func drawWeatherMiniCards(_ ctx: CGContext) {
        let ink = c("0B2A5B")
        let left = CGRect(x: 40, y: 1340, width: 322, height: 170)
        ImageUtil.fillRounded(ctx, left, radius: 34, color: ink.withAlphaComponent(0.82))
        ImageUtil.drawText("SUNSET", in: ctx, x: 68, y: 1386,
                           font: .systemFont(ofSize: 21, weight: .semibold), color: c("FFFFFF", 0.62))
        ImageUtil.drawText("16:58", in: ctx, x: 68, y: 1440,
                           font: .systemFont(ofSize: 40, weight: .heavy), color: c("FFFFFF"))
        ImageUtil.drawText("1h 24m until dusk", in: ctx, x: 68, y: 1480,
                           font: .systemFont(ofSize: 20, weight: .medium), color: c("FFFFFF", 0.60))

        let right = CGRect(x: 40 + 322 + 26, y: 1340, width: 322, height: 170)
        ImageUtil.fillRounded(ctx, right, radius: 34, color: c("FFFFFF", 0.72))
        ImageUtil.drawText("AIR QUALITY", in: ctx, x: right.minX + 28, y: 1386,
                           font: .systemFont(ofSize: 21, weight: .semibold), color: ink.withAlphaComponent(0.62))
        ImageUtil.drawText("42", in: ctx, x: right.minX + 28, y: 1440,
                           font: .systemFont(ofSize: 40, weight: .heavy), color: ink)
        ImageUtil.drawText("Good", in: ctx, x: right.minX + 110, y: 1440,
                           font: .systemFont(ofSize: 22, weight: .bold), color: c("1E9E62"))
        ImageUtil.drawText("PM2.5 · 18 μg/m³", in: ctx, x: right.minX + 28, y: 1480,
                           font: .systemFont(ofSize: 20, weight: .medium), color: ink.withAlphaComponent(0.60))
    }

    // MARK: - Sample 3 · Order

    private static func makeOrder() -> UIImage {
        ImageUtil.render(size: size, scale: 1) { ctx, _ in
            drawOrderBackground(ctx)
            drawStatusBar(ctx, dark: true)
            drawOrderHeader(ctx)
            drawOrderProductCard(ctx)
            drawOrderShippingCard(ctx)
            drawOrderTotalCard(ctx)
            drawHomeIndicator(ctx, dark: true)
        }
    }

    private static func drawOrderBackground(_ ctx: CGContext) {
        let full = CGRect(x: 0, y: 0, width: 750, height: 1624)
        ctx.saveGState()
        ctx.setFillColor(c("F2F3F7").cgColor)
        ctx.fill(full)
        ctx.restoreGState()
        let band = CGRect(x: 0, y: 0, width: 750, height: 430)
        ImageUtil.linearGradient(ctx, rect: band, colors: [c("E9F0FF"), c("F6F1FF")], locations: [0, 1])
    }

    private static func drawOrderHeader(_ ctx: CGContext) {
        let ink = c("111827")
        ctx.saveGState()
        ctx.setStrokeColor(ink.cgColor)
        ctx.setLineWidth(5)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.move(to: CGPoint(x: 76, y: 142)); ctx.addLine(to: CGPoint(x: 52, y: 166)); ctx.addLine(to: CGPoint(x: 76, y: 190))
        ctx.strokePath()
        ctx.restoreGState()
        ImageUtil.drawText("Order Details", in: ctx, x: 375, y: 166,
                           font: .systemFont(ofSize: 40, weight: .heavy), color: ink, align: .center)

        // 状态胶囊
        let pill = CGRect(x: 375 - 118, y: 236, width: 236, height: 58)
        ImageUtil.fillRounded(ctx, pill, radius: 29, color: c("E3F7EC"))
        ctx.saveGState()
        ctx.setFillColor(c("17A45B").cgColor)
        ctx.fillEllipse(in: CGRect(x: 375 - 78 - 13, y: 265 - 13, width: 26, height: 26))
        ctx.setStrokeColor(c("FFFFFF").cgColor)
        ctx.setLineWidth(3.5)
        ctx.move(to: CGPoint(x: 375 - 84, y: 265)); ctx.addLine(to: CGPoint(x: 375 - 79, y: 270)); ctx.addLine(to: CGPoint(x: 375 - 71, y: 260))
        ctx.strokePath()
        ctx.restoreGState()
        ImageUtil.drawText("Delivered", in: ctx, x: 375 + 16, y: 265,
                           font: .systemFont(ofSize: 25, weight: .bold), color: c("12854A"), align: .center)
        ImageUtil.drawText("Arrived Dec 20 · 09:12", in: ctx, x: 375, y: 332,
                           font: .systemFont(ofSize: 22, weight: .medium), color: ink.withAlphaComponent(0.55), align: .center)
    }

    private static func drawOrderProductCard(_ ctx: CGContext) {
        let ink = c("111827")
        let px: CGFloat = 40, py: CGFloat = 396, pw: CGFloat = 670, ph: CGFloat = 188
        ImageUtil.fillRounded(ctx, CGRect(x: px, y: py + 8, width: pw, height: ph), radius: 36, color: ink.withAlphaComponent(0.05))
        ImageUtil.fillRounded(ctx, CGRect(x: px, y: py, width: pw, height: ph), radius: 36, color: c("FFFFFF"))

        let icon = CGRect(x: px + 24, y: py + 24, width: 140, height: 140)
        ctx.saveGState()
        ctx.addPath(ImageUtil.roundedPath(icon, radius: 28).cgPath)
        ctx.clip()
        ImageUtil.linearGradient(ctx, rect: icon, colors: [c("FF9A5C"), c("D9482B")], locations: [0, 1])
        ctx.restoreGState()
        // 盒子小图标
        ImageUtil.fillRounded(ctx, CGRect(x: px + 62, y: py + 74, width: 64, height: 44), radius: 10, color: c("FFFFFF", 0.92))
        ctx.saveGState()
        ctx.setFillColor(c("D9482B").cgColor)
        ctx.fillEllipse(in: CGRect(x: px + 94 - 12, y: py + 96 - 12, width: 24, height: 24))
        ctx.restoreGState()
        ImageUtil.fillRounded(ctx, CGRect(x: px + 80, y: py + 64, width: 24, height: 12), radius: 5, color: c("FFFFFF", 0.92))

        ImageUtil.drawText("ShotCraft Pro", in: ctx, x: px + 192, y: py + 66,
                           font: .systemFont(ofSize: 30, weight: .bold), color: ink)
        ImageUtil.drawText("Lifetime license · Qty 1", in: ctx, x: px + 192, y: py + 108,
                           font: .systemFont(ofSize: 23, weight: .medium), color: ink.withAlphaComponent(0.55))
        ImageUtil.drawText("$0.99", in: ctx, x: px + 192, y: py + 152,
                           font: .systemFont(ofSize: 34, weight: .heavy), color: c("C8431F"))
    }

    private static func drawOrderShippingCard(_ ctx: CGContext) {
        let ink = c("111827")
        let sx: CGFloat = 40, sy: CGFloat = 620, sw: CGFloat = 670, sh: CGFloat = 520
        ImageUtil.fillRounded(ctx, CGRect(x: sx, y: sy + 8, width: sw, height: sh), radius: 36, color: ink.withAlphaComponent(0.05))
        ImageUtil.fillRounded(ctx, CGRect(x: sx, y: sy, width: sw, height: sh), radius: 36, color: c("FFFFFF"))
        ImageUtil.drawText("Shipping Info", in: ctx, x: sx + 32, y: sy + 58,
                           font: .systemFont(ofSize: 30, weight: .heavy), color: ink)

        let labels = ["Recipient", "Phone", "Address", "Order No.", "Account"]
        let values = ["Mr. Cao", "+86 138 0013 8000", "", "SC-20261220-8471", "@qgg1688"]
        for k in 0..<labels.count {
            let ry = sy + 126 + CGFloat(k) * 74
            ImageUtil.drawText(labels[k], in: ctx, x: sx + 32, y: ry,
                               font: .systemFont(ofSize: 22, weight: .semibold), color: ink.withAlphaComponent(0.48))
            if k == 2 {
                ImageUtil.drawText("Room 1203, 88 Caoxi Rd,", in: ctx, x: sx + sw - 32, y: ry - 8,
                                   font: .systemFont(ofSize: 26, weight: .bold), color: ink, align: .right)
                ImageUtil.drawText("Xuhui District, Shanghai", in: ctx, x: sx + sw - 32, y: ry + 24,
                                   font: .systemFont(ofSize: 26, weight: .bold), color: ink, align: .right)
            } else {
                ImageUtil.drawText(values[k], in: ctx, x: sx + sw - 32, y: ry,
                                   font: .systemFont(ofSize: 26, weight: .bold), color: ink, align: .right)
            }
            if k < 4 {
                ctx.saveGState()
                ctx.setFillColor(ink.withAlphaComponent(0.06).cgColor)
                ctx.fill(CGRect(x: sx + 32, y: ry + 37, width: sw - 64, height: 1.5))
                ctx.restoreGState()
            }
        }
    }

    private static func drawOrderTotalCard(_ ctx: CGContext) {
        let ink = c("111827")
        let tx: CGFloat = 40, ty: CGFloat = 1180, tw: CGFloat = 670, th: CGFloat = 230
        ImageUtil.fillRounded(ctx, CGRect(x: tx, y: ty + 8, width: tw, height: th), radius: 36, color: ink.withAlphaComponent(0.05))
        ImageUtil.fillRounded(ctx, CGRect(x: tx, y: ty, width: tw, height: th), radius: 36, color: c("FFFFFF"))
        let soft = ink.withAlphaComponent(0.55)
        ImageUtil.drawText("Subtotal", in: ctx, x: tx + 32, y: ty + 56,
                           font: .systemFont(ofSize: 25, weight: .medium), color: soft)
        ImageUtil.drawText("$0.99", in: ctx, x: tx + tw - 32, y: ty + 56,
                           font: .systemFont(ofSize: 25, weight: .medium), color: soft, align: .right)
        ImageUtil.drawText("Tax", in: ctx, x: tx + 32, y: ty + 104,
                           font: .systemFont(ofSize: 25, weight: .medium), color: soft)
        ImageUtil.drawText("$0.00", in: ctx, x: tx + tw - 32, y: ty + 104,
                           font: .systemFont(ofSize: 25, weight: .medium), color: soft, align: .right)
        ImageUtil.drawText("Total paid", in: ctx, x: tx + 32, y: ty + 176,
                           font: .systemFont(ofSize: 30, weight: .heavy), color: ink)
        ImageUtil.drawText("$0.99", in: ctx, x: tx + tw - 32, y: ty + 176,
                           font: .systemFont(ofSize: 30, weight: .heavy), color: c("C8431F"), align: .right)
        ImageUtil.fillRounded(ctx, CGRect(x: 60, y: 1460, width: 630, height: 86), radius: 43, color: ink)
        ImageUtil.drawText("Track Package", in: ctx, x: 375, y: 1504,
                           font: .systemFont(ofSize: 29, weight: .bold), color: c("FFFFFF"), align: .center)
    }
}
