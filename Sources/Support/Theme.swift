import SwiftUI
import UIKit

/// ShotCraft 的「暗房冲印台 × 设计工作室」配色，与已验收的 Mini-App 一一对应。
/// 白天是相纸般的暖纸底 + 墨黑文字 + 朱砂红快门色；夜里是同一间暗房关了灯：深炭底 + 珊瑚朱砂亮色。
enum Theme {
    // 背景
    static var paper: Color { .adaptive(light: "F2EFE9", dark: "121110") }
    static var card: Color { .adaptive(light: "FCFBF8", dark: "1C1A18") }
    static var card2: Color { .adaptive(light: "1B1917", dark: "FFFFFF", lightAlpha: 0.06, darkAlpha: 0.075) }
    static var fill: Color { .adaptive(light: "1B1917", dark: "FFFFFF", lightAlpha: 0.06, darkAlpha: 0.075) }
    static var fill2: Color { .adaptive(light: "1B1917", dark: "FFFFFF", lightAlpha: 0.11, darkAlpha: 0.12) }
    static var sheet: Color { .adaptive(light: "FCFBF8", dark: "1C1A18") }
    static var stage: Color { .adaptive(light: "1B1917", dark: "FFFFFF", lightAlpha: 0.055, darkAlpha: 0.07) }

    // 墨色
    static var ink: Color { .adaptive(light: "1B1917", dark: "F5F1EA") }
    static var ink2: Color { .adaptive(light: "4B453D", dark: "D9D2C7") }
    static var muted: Color { .adaptive(light: "6B645B", dark: "B9B1A5") }
    static var faint: Color { .adaptive(light: "9A9287", dark: "8A8378") }
    static var line: Color { .adaptive(light: "1B1917", dark: "F5F1EA", lightAlpha: 0.12, darkAlpha: 0.13) }
    static var line2: Color { .adaptive(light: "1B1917", dark: "F5F1EA", lightAlpha: 0.06, darkAlpha: 0.07) }

    // 主色：朱砂快门红
    static var accent: Color { .adaptive(light: "C8431F", dark: "FF876B") }
    static var accentDeep: Color { .adaptive(light: "A53515", dark: "FFAD97") }
    static var accentSoft: Color { .adaptive(light: "C8431F", dark: "FF876B", lightAlpha: 0.10, darkAlpha: 0.16) }
    static var accentLine: Color { .adaptive(light: "C8431F", dark: "FF876B", lightAlpha: 0.55, darkAlpha: 0.55) }
    static var onAccent: Color { .adaptive(light: "FFF8F5", dark: "23110A") }

    // 语义色
    static var danger: Color { .adaptive(light: "C9372A", dark: "FF6B6B") }
    static var good: Color { .adaptive(light: "1F8A5B", dark: "4ADE9B") }
    static var gold: Color { .adaptive(light: "B07A12", dark: "F2B84B") }
    static var proGold: Color { .adaptive(light: "D99A1E", dark: "F2B84B") }
    static var onGold: Color { .fixed("241D14") }
    static var proText: Color { .fixed("FFF8F5") }

    static var accentGradient: LinearGradient {
        LinearGradient(colors: [Color(hex: "DA5A34"), Color(hex: "B63A19")],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var accentGradientDark: LinearGradient {
        LinearGradient(colors: [Color(hex: "FF9C80"), Color(hex: "F0714F")],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// 付费墙英雄卡：深炭到朱砂的暗房渐变。
    static var proGradient: LinearGradient {
        LinearGradient(colors: [Color(hex: "1E1512"), Color(hex: "3A1A10"), Color(hex: "7A2A12")],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var goldGradient: LinearGradient {
        LinearGradient(colors: [Color(hex: "F5C25B"), Color(hex: "DE9A24")],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static let corner: CGFloat = 22

    /// 标题衬线（New York），取 Bodoni Moda 的编辑感。
    static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    static func text(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    /// 首页背后的柔光（与 Mini-App 的纸面光感一致）。
    static var pageGlow: some View {
        ZStack {
            RadialGradient(colors: [Theme.accentSoft, .clear], center: UnitPoint(x: 0.9, y: 0.0),
                           startRadius: 10, endRadius: 320)
            RadialGradient(colors: [Theme.accentSoft, .clear], center: UnitPoint(x: 0.0, y: 0.9),
                           startRadius: 10, endRadius: 300)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
