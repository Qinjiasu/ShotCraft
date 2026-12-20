import SwiftUI

/// 为什么弹出付费墙：碰到 Pro 的渐变背景、Mac 样机、多图拼接、水印自定义或批量导出时给出对应说明。
enum ProReason {
    case general
    case gradientBg
    case macFrame
    case stitchLimit
    case watermark
    case batchExport

    var message: String {
        switch self {
        case .general:
            return L10n.t("Unlock every gradient background, the Mac frame, unlimited stitching, custom watermarks and batch export.")
        case .gradientBg:
            return L10n.t("All 6 gradient backgrounds are part of ShotCraft Pro.")
        case .macFrame:
            return L10n.t("The Mac window frame is part of ShotCraft Pro.")
        case .stitchLimit:
            return L10n.t("The free plan stitches up to 3 images. Pro stitches as many as you like.")
        case .watermark:
            return L10n.t("Customise the watermark text, opacity and density with Pro.")
        case .batchExport:
            return L10n.t("Save every slice to Photos in one tap with Pro.")
        }
    }
}

/// 碰到免费额度或 Pro 功能时弹出来的付费墙：$0.99 一次买断，无订阅。
struct ProPaywallView: View {
    let reason: ProReason

    @EnvironmentObject private var store: StoreManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: L10n.t("ShotCraft Pro")) { dismiss() }

            ScrollView {
                VStack(spacing: 16) {
                    heroCard
                    featureCard
                    Text(reason.message)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)

                    if let error = store.errorMessage {
                        Text(error)
                            .font(.system(size: 12))
                            .foregroundStyle(Color(hex: "EE857A"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12)
                    }

                    VStack(spacing: 10) {
                        Button {
                            Task {
                                let success = await store.purchasePro()
                                if success {
                                    Haptics.success()
                                    dismiss()
                                }
                            }
                        } label: {
                            HStack(spacing: 8) {
                                if store.isPurchasing {
                                    ProgressView()
                                        .progressViewStyle(.circular)
                                        .tint(Theme.onGold)
                                } else {
                                    Image(systemName: "crown.fill")
                                        .font(.system(size: 14, weight: .bold))
                                    Text(store.isPro ? L10n.t("Pro unlocked") : L10n.f("Unlock Pro for %@", store.displayPrice))
                                        .font(.system(size: 16, weight: .heavy))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .foregroundStyle(Theme.onGold)
                            .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(Theme.goldGradient))
                            .shadow(color: Theme.proGold.opacity(0.35), radius: 14, y: 6)
                        }
                        .buttonStyle(.plain)
                        .disabled(store.isPurchasing || store.isPro)

                        HStack(spacing: 22) {
                            Button(L10n.t("Restore purchase")) {
                                Task {
                                    await store.restorePurchases()
                                    if store.isPro {
                                        Haptics.success()
                                        dismiss()
                                    }
                                }
                            }
                            Button(L10n.t("Maybe later")) { dismiss() }
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.ink2)
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 4)

                    Text(L10n.t("One-time purchase, no subscription, family sharing supported. Billed through the App Store."))
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.faint)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 18)
                        .padding(.bottom, 12)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
            }
        }
        .background(Theme.sheet.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onAppear { store.clearError() }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SHOTCRAFT PRO")
                .font(Theme.mono(10.5, weight: .semibold))
                .tracking(2)
                .foregroundStyle(Theme.proGold.opacity(0.9))

            VStack(alignment: .leading, spacing: 4) {
                Text(store.isPro ? L10n.t("Pro unlocked") : L10n.f("%@ · lifetime", store.displayPrice))
                    .font(Theme.display(26, weight: .bold))
                    .foregroundStyle(Theme.proText)
                Text(L10n.t("Lifetime · pay once, keep forever"))
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.proText.opacity(0.75))
            }

            VStack(alignment: .leading, spacing: 7) {
                proLine(L10n.t("All 6 gradient backgrounds"))
                proLine(L10n.t("Mac window mockup frame"))
                proLine(L10n.t("Unlimited long-image stitching"))
                proLine(L10n.t("Custom watermark — text, opacity & density"))
                proLine(L10n.t("One-tap batch export of every slice"))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.proGradient)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.proGold.opacity(0.35), lineWidth: 1)
        )
    }

    private func proLine(_ text: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Theme.proGold)
            Text(text)
                .font(.system(size: 13.5))
                .foregroundStyle(Theme.proText.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var featureCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            featureRow(icon: "paintpalette.fill",
                       title: L10n.t("All gradient backgrounds"),
                       detail: L10n.t("Aurora, Sunset, Ocean, Mint, Dusk & Peach — every gradient unlocks with Pro."))
            featureRow(icon: "macwindow",
                       title: L10n.t("Mac window frame"),
                       detail: L10n.t("Wrap your screenshot in a clean Mac window with traffic-light dots."))
            featureRow(icon: "square.stack.3d.up.fill",
                       title: L10n.t("Unlimited stitching"),
                       detail: L10n.t("The free plan stitches up to 3 images. Pro stitches as many as you like."))
            featureRow(icon: "signature",
                       title: L10n.t("Custom watermark"),
                       detail: L10n.t("Change the watermark text, opacity and density — the default stays @Qgg1688."))
            featureRow(icon: "square.and.arrow.down.on.square",
                       title: L10n.t("Batch export slices"),
                       detail: L10n.t("Save all 9 grid tiles — or 4 or 3 — to Photos in one tap."))
            featureRow(icon: "infinity",
                       title: L10n.t("Free core stays free"),
                       detail: L10n.t("Basic mockups, basic stitching, mosaic annotating and slicing are always free."))
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line2, lineWidth: 1))
    }

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(.system(size: 12.5))
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
