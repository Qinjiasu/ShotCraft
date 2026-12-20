import SwiftUI

enum ShotTab: String, CaseIterable, Identifiable {
    case mockup
    case stitch
    case annotate
    case slice

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .mockup: return "Mockup"
        case .stitch: return "Stitch"
        case .annotate: return "Annotate"
        case .slice: return "Slice"
        }
    }

    var symbol: String {
        switch self {
        case .mockup: return "iphone"
        case .stitch: return "square.stack.3d.up.fill"
        case .annotate: return "highlighter"
        case .slice: return "scissors"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var appearance: AppearanceStore
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var toast: ToastCenter
    @Environment(\.openURL) private var openURL

    @State private var tab: ShotTab = .mockup
    @State private var showSettings = false

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()
            Theme.pageGlow

            VStack(spacing: 0) {
                header
                // 四个工作台都留在视图树里，切到别的标签再回来时进度与图片都还在。
                ZStack {
                    MockupView()
                        .opacity(tab == .mockup ? 1 : 0)
                        .allowsHitTesting(tab == .mockup)
                        .accessibilityHidden(tab != .mockup)
                    StitchView()
                        .opacity(tab == .stitch ? 1 : 0)
                        .allowsHitTesting(tab == .stitch)
                        .accessibilityHidden(tab != .stitch)
                    AnnotateView()
                        .opacity(tab == .annotate ? 1 : 0)
                        .allowsHitTesting(tab == .annotate)
                        .accessibilityHidden(tab != .annotate)
                    SliceView()
                        .opacity(tab == .slice ? 1 : 0)
                        .allowsHitTesting(tab == .slice)
                        .accessibilityHidden(tab != .slice)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                tabBar
            }

            if let message = toast.message {
                VStack {
                    Spacer()
                    ToastView(text: message)
                        .padding(.bottom, 92)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                .allowsHitTesting(false)
                .zIndex(50)
            }
        }
        .animation(.easeInOut(duration: 0.18), value: toast.message)
        .sheet(isPresented: $showSettings) {
            SettingsSheet()
                .appAppearance()
        }
    }

    // MARK: - 顶栏

    private var header: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.accentGradient)
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: "camera.aperture")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(Theme.onAccent)
                )
                .shadow(color: Theme.accent.opacity(0.35), radius: 10, x: 0, y: 5)

            VStack(alignment: .leading, spacing: 1) {
                Text("ShotCraft")
                    .font(Theme.display(25, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text(L10n.t("4-in-1 screenshot studio · on-device"))
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)

            Button {
                if let url = AppLinks.xURL { openURL(url) }
            } label: {
                Text("𝕏")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.ink2)
                    .frame(width: 36, height: 36)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.fill))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("@Qgg1688")

            ThemeToggleButton(size: 36)

            Button {
                Haptics.tap()
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Theme.ink2)
                    .frame(width: 36, height: 36)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.fill))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.t("Settings"))
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
        .padding(.bottom, 8)
        .background(Theme.paper.opacity(0.9))
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.line2).frame(height: 1)
        }
    }

    // MARK: - 底部标签栏

    private var tabBar: some View {
        HStack(spacing: 4) {
            ForEach(ShotTab.allCases) { item in
                let on = tab == item
                Button {
                    switchTab(item)
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 20, weight: .semibold))
                        Text(L10n.t(item.titleKey))
                            .font(.system(size: 11.5, weight: .bold))
                    }
                    .foregroundStyle(on ? Theme.accentDeep : Theme.muted)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .overlay(alignment: .top) {
                        if on {
                            Capsule().fill(Theme.accent).frame(width: 18, height: 3)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? [.isSelected] : [])
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 4)
        .background(Theme.paper.opacity(0.95).ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.line2).frame(height: 1)
        }
    }

    private func switchTab(_ next: ShotTab) {
        guard next != tab else { return }
        Haptics.tap()
        tab = next
    }
}
