import PhotosUI
import SwiftUI
import UIKit

/// 简单换行布局：让 chips 和色卡在窄屏上自动换行。
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth.isInfinite ? max(0, x - spacing) : maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxWidth = bounds.width
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: bounds.minX + x, y: bounds.minY + y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

struct MockupView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var toast: ToastCenter

    @State private var device: MockDevice = .iphone
    @State private var background: MockBackground = MockCatalog.defaultBackground
    @State private var padValue: Double = 72
    @State private var radiusValue: Double = 30
    @State private var shadowValue: Double = 60

    @State private var source: UIImage = SampleArt.music
    @State private var sampleIndex: Int? = 0
    @State private var pickerItem: PhotosPickerItem?

    @State private var preview: UIImage?
    @State private var previewTask: Task<Void, Never>?

    @State private var shareItems: ShareItems?
    @State private var showPaywall = false
    @State private var paywallReason: ProReason = .general

    private var spec: MockupSpec {
        MockupSpec(device: device, background: background,
                   padding: CGFloat(padValue), radius: CGFloat(radiusValue), shadow: CGFloat(shadowValue))
    }

    private let swatchColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                stage
                actionBar
                sourceCard
                styleCard
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)
            .padding(.bottom, 26)
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear { refreshPreview() }
        .onChange(of: pickerItem) { _, item in loadPicked(item) }
        .sheet(item: $shareItems) { payload in
            ActivityShareSheet(items: payload.items)
                .appAppearance()
        }
        .sheet(isPresented: $showPaywall) {
            ProPaywallView(reason: paywallReason)
                .appAppearance()
        }
    }

    // MARK: - 预览台

    private var stage: some View {
        VStack {
            if let preview {
                Image(uiImage: preview)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 430)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                ProgressView()
                    .frame(height: 240)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Theme.stage))
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            ActionButton(title: L10n.t("Export HD PNG"), icon: "arrow.down.to.line", kind: .primary) {
                export(share: false)
            }
            ActionButton(title: L10n.t("Share"), icon: "square.and.arrow.up", kind: .outline) {
                export(share: true)
            }
            .frame(width: 108)
        }
    }

    // MARK: - 选图

    private var sourceCard: some View {
        SectionCard(title: L10n.t("Screenshot"),
                    trailing: "\(Int(source.size.width)) × \(Int(source.size.height))") {
            FlowLayout(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    ChipButton(title: L10n.t(sampleTitle(index)), selected: sampleIndex == index) {
                        selectSample(index)
                    }
                }
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 14, weight: .semibold))
                        Text(L10n.t("Upload image"))
                            .font(.system(size: 13.5, weight: .bold))
                    }
                    .padding(.horizontal, 13)
                    .frame(minHeight: 40)
                    .foregroundStyle(Theme.accentDeep)
                    .background(Capsule().fill(Theme.accentSoft))
                    .overlay(Capsule().stroke(Theme.accent.opacity(0.5), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func sampleTitle(_ index: Int) -> String {
        switch index {
        case 0: return "Sample · Music"
        case 1: return "Sample · Weather"
        default: return "Sample · Order"
        }
    }

    // MARK: - 边框 / 背景 / 滑杆

    private var styleCard: some View {
        SectionCard(title: L10n.t("Device frame")) {
            FlowLayout(spacing: 8) {
                ForEach(MockDevice.allCases) { option in
                    ChipButton(title: L10n.t(option.titleKey),
                               selected: device == option,
                               locked: option.isPro && !store.isPro) {
                        chooseDevice(option)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.t("Background · gradients & solids"))
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(Theme.muted)
                Text(L10n.t("Gradients"))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Theme.faint)
                LazyVGrid(columns: swatchColumns, spacing: 8) {
                    ForEach(MockCatalog.gradients) { gradient in
                        SwatchButton(style: .gradient(gradient.colors),
                                     selected: background == .gradient(gradient.id),
                                     locked: !store.isPro,
                                     label: L10n.t(gradient.nameKey)) {
                            chooseBackground(.gradient(gradient.id))
                        }
                    }
                }
                Text(L10n.t("Solids"))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Theme.faint)
                    .padding(.top, 2)
                LazyVGrid(columns: swatchColumns, spacing: 8) {
                    ForEach(MockCatalog.solids) { solid in
                        SwatchButton(style: .solid(solid.id),
                                     selected: background == .solid(solid.id),
                                     light: solid.isLight,
                                     label: L10n.t(solid.nameKey)) {
                            chooseBackground(.solid(solid.id))
                        }
                    }
                }
            }
            .padding(.top, 2)

            VStack(spacing: 2) {
                SliderRow(title: L10n.t("Padding"), valueText: "\(Int(padValue))",
                          value: $padValue, range: 16...140, step: 2) { schedulePreview() }
                SliderRow(title: L10n.t("Corner radius"), valueText: "\(Int(radiusValue))",
                          value: $radiusValue, range: 0...80, step: 2) { schedulePreview() }
                SliderRow(title: L10n.t("Shadow"), valueText: "\(Int(shadowValue))%",
                          value: $shadowValue, range: 0...100, step: 5) { schedulePreview() }
            }
            .padding(.top, 2)
        }
    }

    // MARK: - 动作

    private func selectSample(_ index: Int) {
        source = SampleArt.image(index)
        sampleIndex = index
        schedulePreview()
    }

    private func loadPicked(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                let normalized = ImageUtil.normalized(image, maxSide: 2400)
                source = normalized
                sampleIndex = nil
                pickerItem = nil
                schedulePreview()
            } else {
                pickerItem = nil
                toast.show(L10n.t("Couldn't read that image, try another"))
            }
        }
    }

    private func chooseDevice(_ option: MockDevice) {
        if option.isPro && !store.isPro {
            paywallReason = .macFrame
            showPaywall = true
            return
        }
        device = option
        schedulePreview()
    }

    private func chooseBackground(_ option: MockBackground) {
        if option.isPro && !store.isPro {
            paywallReason = .gradientBg
            showPaywall = true
            return
        }
        background = option
        schedulePreview()
    }

    private func schedulePreview() {
        previewTask?.cancel()
        previewTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 40_000_000)
            guard !Task.isCancelled else { return }
            refreshPreview()
        }
    }

    private func refreshPreview() {
        preview = MockupRenderer.render(source: source, spec: spec, longSide: 1000)
    }

    private func export(share: Bool) {
        let image = MockupRenderer.render(source: source, spec: spec, longSide: 2400)
        if share {
            shareItems = ShareItems(items: [image])
            return
        }
        PhotoSaver.save([image]) { ok in
            if ok {
                Haptics.success()
                toast.show(L10n.f("HD PNG saved (%@×%@)", "\(Int(image.size.width))", "\(Int(image.size.height))"))
            } else {
                Haptics.warning()
                toast.show(L10n.t("Couldn't save to Photos. Check photo access in Settings."))
            }
        }
    }
}
