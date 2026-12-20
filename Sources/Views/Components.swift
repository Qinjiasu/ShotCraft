import SafariServices
import SwiftUI
import UIKit

// MARK: - Toast

/// 底部悬浮提示：导出成功、水印开关之类的小反馈。
@MainActor
final class ToastCenter: ObservableObject {
    static let shared = ToastCenter()

    @Published var message: String?
    private var hideTask: Task<Void, Never>?

    func show(_ text: String) {
        message = text
        hideTask?.cancel()
        hideTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_300_000_000)
            guard !Task.isCancelled else { return }
            self?.message = nil
        }
    }

    func hide() {
        hideTask?.cancel()
        message = nil
    }
}

struct ToastView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color(hex: "FBF7F1"))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Capsule().fill(Color(hex: "181411").opacity(0.94)))
            .shadow(color: Color.black.opacity(0.35), radius: 14, y: 6)
            .padding(.horizontal, 24)
    }
}

// MARK: - Cards & headings

struct SectionCard<Content: View>: View {
    let title: String
    var subtitle: String? = nil
    var trailing: String? = nil
    private let content: Content

    init(title: String, subtitle: String? = nil, trailing: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(title)
                    .font(.system(size: 15.5, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 4)
                if let trailing {
                    Text(trailing)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 12.5))
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            content
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous).stroke(Theme.line2, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.07), radius: 16, y: 9)
    }
}

struct NoteText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12.5))
            .foregroundStyle(Theme.muted)
            .fixedSize(horizontal: false, vertical: true)
            .lineSpacing(2)
    }
}

struct SheetHeader: View {
    let title: String
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text(title)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
            Spacer(minLength: 8)
            Button {
                onClose()
                Haptics.tap()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.ink2)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Theme.fill))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.t("Close"))
        }
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(Theme.line2)
            .frame(height: 1)
    }
}

// MARK: - Buttons, chips & swatches

struct ActionButton: View {
    enum Kind { case primary, outline, soft }

    let title: String
    var icon: String? = nil
    var kind: Kind = .outline
    var height: CGFloat = 50
    var fontSize: CGFloat = 15
    let action: () -> Void

    private var foreground: Color {
        switch kind {
        case .primary: return Theme.onAccent
        case .outline, .soft: return Theme.ink
        }
    }

    private var background: AnyShapeStyle {
        switch kind {
        case .primary: return AnyShapeStyle(Theme.accentGradient)
        case .outline: return AnyShapeStyle(Theme.fill)
        case .soft: return AnyShapeStyle(Theme.fill)
        }
    }

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: fontSize + 1, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: fontSize, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity, minHeight: height)
            .padding(.horizontal, 14)
            .foregroundStyle(foreground)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(background))
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct ChipButton: View {
    let title: String
    var selected: Bool = false
    var locked: Bool = false
    var symbol: String? = nil
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 5) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.system(size: 13, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 13.5, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                if locked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 9, weight: .bold))
                        .opacity(0.8)
                }
            }
            .padding(.horizontal, 13)
            .frame(minHeight: 40)
            .foregroundStyle(selected ? Theme.accentDeep : Theme.ink2)
            .background(Capsule().fill(selected ? Theme.accentSoft : Theme.fill))
            .overlay(Capsule().stroke(selected ? Theme.accent : Color.clear, lineWidth: 1.5))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

enum SwatchStyle {
    case gradient([String])
    case solid(String)
}

struct SwatchButton: View {
    let style: SwatchStyle
    let selected: Bool
    var locked: Bool = false
    var light: Bool = false
    var label: String = ""
    let action: () -> Void

    private var background: AnyShapeStyle {
        switch style {
        case .solid(let hex):
            return AnyShapeStyle(Color(hex: hex))
        case .gradient(let hexes):
            return AnyShapeStyle(LinearGradient(colors: hexes.map { Color(hex: $0) },
                                                startPoint: .topLeading, endPoint: .bottomTrailing))
        }
    }

    var body: some View {
        Button {
            Haptics.select()
            action()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous).fill(background)
                if locked {
                    RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Color.black.opacity(0.30))
                    Image(systemName: "lock.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(light ? Theme.line : Color.clear, lineWidth: 1.5))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(selected ? Theme.accent : Color.clear, lineWidth: 2.5)
                .padding(-3))
            .contentShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label.isEmpty ? L10n.t("Background") : label)
    }
}

struct ProBadge: View {
    var body: some View {
        Text("PRO")
            .font(.system(size: 9.5, weight: .bold))
            .tracking(0.6)
            .foregroundStyle(Theme.onAccent)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(Theme.accentGradient))
    }
}

// MARK: - Sliders & inputs

struct SliderRow: View {
    let title: String
    let valueText: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    var enabled: Bool = true
    var onChange: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 10) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(enabled ? Theme.ink2 : Theme.faint)
                .frame(width: 76, alignment: .leading)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Slider(value: $value, in: range, step: step) { editing in
                if !editing { onChange?() }
            }
            .tint(Theme.accent)
            .disabled(!enabled)
            .opacity(enabled ? 1 : 0.45)
            .onChange(of: value) { _, _ in onChange?() }
            Text(valueText)
                .font(Theme.mono(12.5, weight: .medium))
                .foregroundStyle(Theme.muted)
                .frame(width: 46, alignment: .trailing)
                .monospacedDigit()
        }
        .frame(minHeight: 38)
    }
}

/// 设置面板里的一行：图标、标题、副标题、右侧数值与箭头。
struct SettingsRow: View {
    let icon: String
    let title: String
    var subtitle: String? = nil
    var value: String? = nil
    var arrow: Bool = false
    var tint: Color? = nil
    var badge: String? = nil
    var action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(tint ?? Theme.accent)
                    .frame(width: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 12.5))
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 6)
                if let badge {
                    ProBadge()
                }
                if let value {
                    Text(value)
                        .font(.system(size: 13.5))
                        .foregroundStyle(Theme.ink2)
                        .lineLimit(1)
                }
                if arrow {
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.faint)
                }
            }
            .padding(.vertical, 11)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - System sheets

struct ShareItems: Identifiable {
    let id = UUID()
    let items: [Any]
}

/// 系统分享面板：发微信、存相册、发 X 都由用户自己选。
struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct SafariTarget: Identifiable {
    let id = UUID()
    let url: URL
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let configuration = SFSafariViewController.Configuration()
        configuration.entersReaderIfAvailable = false
        configuration.barCollapsingEnabled = true
        let controller = SFSafariViewController(url: url, configuration: configuration)
        controller.preferredControlTintColor = UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? "FF876B" : "C8431F")
        }
        controller.dismissButtonStyle = .close
        return controller
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
