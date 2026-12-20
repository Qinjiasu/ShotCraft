import StoreKit
import SwiftUI
import UIKit

/// 设置面板：Pro、外观、语言、推荐分享、反馈邮件、去评分、𝕏、隐私、支持与关于。
struct SettingsSheet: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var appearance: AppearanceStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    @State private var showPaywall = false
    @State private var safariTarget: SafariTarget?
    @State private var shareItems: ShareItems?

    private var isPro: Bool { store.isPro }

    private var version: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: L10n.t("Settings")) { dismiss() }

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    NoteText(text: L10n.t("ShotCraft · a 4-in-1 on-device screenshot studio. Images stay in memory on this device and are never uploaded."))
                    proCard
                    appearanceCard
                    contactCard
                    aboutCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 30)
            }
        }
        .background(Theme.sheet.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .sheet(isPresented: $showPaywall) {
            ProPaywallView(reason: .general)
                .appAppearance()
        }
        .sheet(item: $safariTarget) { target in
            SafariView(url: target.url)
                .ignoresSafeArea()
                .appAppearance()
        }
        .sheet(item: $shareItems) { payload in
            ActivityShareSheet(items: payload.items)
                .appAppearance()
        }
    }

    // MARK: - Pro + 语言

    private var proCard: some View {
        VStack(spacing: 0) {
            SettingsRow(icon: "crown.fill",
                        title: "ShotCraft Pro",
                        subtitle: isPro ? L10n.t("Pro unlocked") : L10n.t("Lifetime · pay once, keep forever"),
                        value: isPro ? nil : "\(store.displayPrice) →",
                        tint: Theme.proGold,
                        badge: isPro ? "PRO" : nil) {
                if !isPro {
                    showPaywall = true
                }
            }
            Hairline()
            SettingsRow(icon: "globe",
                        title: L10n.t("Language"),
                        subtitle: L10n.t("Switch between Chinese and English instantly."),
                        value: appearance.isChinese ? "中文" : "English") {
                appearance.toggleLanguage()
                Haptics.select()
            }
        }
        .padding(.horizontal, 14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line2, lineWidth: 1))
    }

    // MARK: - 外观

    private var appearanceCard: some View {
        SectionCard(title: L10n.t("Appearance")) {
            AppearancePicker()
        }
    }

    // MARK: - 推荐与支持

    private var contactCard: some View {
        VStack(spacing: 0) {
            SettingsRow(icon: "square.and.arrow.up",
                        title: L10n.t("Recommend to a friend"),
                        subtitle: L10n.t("Share ShotCraft with someone — always voluntary.")) {
                Haptics.tap()
                shareItems = ShareItems(items: [Invite.message, SharePosterRenderer.render()])
            }
            Hairline()
            SettingsRow(icon: "envelope",
                        title: L10n.t("Feedback"),
                        subtitle: L10n.f("Write to %@", AppLinks.mail),
                        arrow: true) {
                if let url = AppLinks.mailto {
                    openURL(url)
                }
            }
            Hairline()
            SettingsRow(icon: "star.fill",
                        title: L10n.t("Rate us"),
                        subtitle: L10n.t("A five-star helps a lot."),
                        tint: Theme.gold) {
                Haptics.tap()
                requestReview()
            }
            Hairline()
            SettingsRow(icon: "star.bubble",
                        title: L10n.t("Rate on the App Store"),
                        subtitle: L10n.t("Open the App Store review page."),
                        arrow: true) {
                if let url = AppLinks.ratingURL {
                    openURL(url)
                }
            }
            Hairline()
            SettingsRow(icon: "at",
                        title: "𝕏 @Qgg1688",
                        subtitle: L10n.t("The maker, daily."),
                        arrow: true) {
                if let url = AppLinks.xURL {
                    openURL(url)
                }
            }
            Hairline()
            SettingsRow(icon: "hand.raised",
                        title: L10n.t("Privacy policy"),
                        arrow: true) {
                if let url = AppLinks.privacyURL {
                    safariTarget = SafariTarget(url: url)
                }
            }
            Hairline()
            SettingsRow(icon: "questionmark.circle",
                        title: L10n.t("Technical support"),
                        arrow: true) {
                if let url = AppLinks.supportURL {
                    safariTarget = SafariTarget(url: url)
                }
            }
        }
        .padding(.horizontal, 14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line2, lineWidth: 1))
    }

    // MARK: - 关于

    private var aboutCard: some View {
        SectionCard(title: L10n.t("About")) {
            VStack(alignment: .leading, spacing: 9) {
                Text(L10n.t("Four tools — mockup, stitch, annotate and slice — rendered locally on your iPhone with Core Graphics and Core Image. No account, no server, no tracking."))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Text(L10n.t("Images are processed in memory only; only lightweight settings (appearance, language, watermark) are saved on this device."))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Hairline()
                HStack {
                    Text("ShotCraft")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(Theme.ink2)
                    Spacer()
                    Text(version)
                        .font(Theme.mono(12, weight: .medium))
                        .foregroundStyle(Theme.faint)
                }
            }
        }
    }
}
