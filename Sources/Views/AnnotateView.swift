import PhotosUI
import SwiftUI
import UIKit

struct AnnotateView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var toast: ToastCenter

    @State private var source: UIImage = SampleArt.order
    @State private var sampleIndex: Int? = 2
    @State private var ops: [AnnOp] = []
    @State private var tool: AnnTool = .mosaic
    @State private var draftOp: AnnOp?
    @State private var dragStart: CGPoint?

    @State private var pickerItem: PhotosPickerItem?
    @State private var preview: UIImage?

    @AppStorage("shotcraft.wm.on") private var wmOn: Bool = false
    @AppStorage("shotcraft.wm.text") private var wmText: String = "@Qgg1688"
    @AppStorage("shotcraft.wm.opacity") private var wmOpacity: Double = 22
    @AppStorage("shotcraft.wm.density") private var wmDensity: Int = 3

    @State private var clearArmed = false
    @State private var clearTask: Task<Void, Never>?

    @State private var shareItems: ShareItems?
    @State private var showPaywall = false
    @State private var paywallReason: ProReason = .general

    private var watermark: WatermarkSettings {
        WatermarkSettings(isOn: wmOn, text: wmText, opacity: CGFloat(wmOpacity), density: wmDensity)
    }

    private var currentOps: [AnnOp] {
        if let draftOp { return ops + [draftOp] }
        return ops
    }

    private var densityBinding: Binding<Double> {
        Binding(get: { Double(wmDensity) }, set: { wmDensity = max(1, min(5, Int($0.rounded()))) })
    }

    private let toolColumns = Array(repeating: GridItem(.flexible(), spacing: 7), count: 5)

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                stage
                actionBar
                toolsCard
                watermarkCard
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

    // MARK: - 画布

    private var stage: some View {
        GeometryReader { geo in
            ZStack {
                if let preview {
                    Image(uiImage: preview)
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                } else {
                    ProgressView()
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local)
                    .onChanged { value in handleDragChanged(value.location, in: geo.size) }
                    .onEnded { value in handleDragEnded(value.location, in: geo.size) }
            )
        }
        .frame(height: 452)
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Theme.stage))
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            ActionButton(title: L10n.t("Export HD PNG"), icon: "arrow.down.to.line", kind: .primary) {
                export(share: false)
            }
            Button {
                Haptics.tap()
                export(share: true)
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 50, height: 50)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.fill))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.t("Share"))

            Button {
                undo()
            } label: {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 50, height: 50)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.fill))
            }
            .buttonStyle(.plain)
            .disabled(ops.isEmpty)
            .opacity(ops.isEmpty ? 0.38 : 1)
            .accessibilityLabel(L10n.t("Undo"))
        }
    }

    // MARK: - 工具

    private var toolsCard: some View {
        SectionCard(title: L10n.t("Privacy tools"),
                    trailing: "\(Int(source.size.width)) × \(Int(source.size.height))") {
            FlowLayout(spacing: 8) {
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

                ChipButton(title: L10n.t("Sample · Music"), selected: sampleIndex == 0) { selectSample(0) }
                ChipButton(title: L10n.t("Sample · Order"), selected: sampleIndex == 2) { selectSample(2) }
                ChipButton(title: L10n.t("Sample · Weather"), selected: sampleIndex == 1) { selectSample(1) }
            }

            LazyVGrid(columns: toolColumns, spacing: 7) {
                ForEach(AnnTool.allCases) { item in
                    Button {
                        tool = item
                        Haptics.select()
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 21, weight: .semibold))
                            Text(L10n.t(item.titleKey))
                                .font(.system(size: 10.5, weight: .bold))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .minimumScaleFactor(0.75)
                        }
                        .frame(maxWidth: .infinity, minHeight: 68)
                        .padding(.horizontal, 2)
                        .foregroundStyle(tool == item ? Theme.accentDeep : Theme.ink2)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(tool == item ? Theme.accentSoft : Theme.fill))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(tool == item ? Theme.accent : Color.clear, lineWidth: 1.5))
                        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(tool == item ? [.isSelected] : [])
                }
            }
            .padding(.top, 2)

            NoteText(text: L10n.t("Press and drag on the image to draw. Pick another tool for a new mark."))
        }
    }

    // MARK: - 防盗水印

    private var watermarkCard: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.t("Anti-theft watermark"))
                        .font(.system(size: 15.5, weight: .heavy))
                        .foregroundStyle(Theme.ink)
                    Text(L10n.t("Diagonal watermark"))
                        .font(.system(size: 12.5))
                        .foregroundStyle(Theme.muted)
                    Text(L10n.t("Default @Qgg1688 · text, opacity & density"))
                        .font(.system(size: 12.5))
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Button {
                    wmOn.toggle()
                    Haptics.tap()
                    refreshPreview()
                    toast.show(wmOn ? L10n.t("Watermark on") : L10n.t("Watermark off"))
                } label: {
                    Capsule()
                        .fill(wmOn ? Theme.accent : Theme.fill2)
                        .frame(width: 54, height: 32)
                        .overlay(alignment: wmOn ? .trailing : .leading) {
                            Circle()
                                .fill(wmOn ? Color.white : Theme.card)
                                .frame(width: 26, height: 26)
                                .padding(3)
                                .shadow(color: Color.black.opacity(0.22), radius: 3, y: 1)
                        }
                        .animation(.easeInOut(duration: 0.16), value: wmOn)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.t("Anti-theft watermark"))
                .accessibilityValue(wmOn ? L10n.t("On") : L10n.t("Off"))
            }

            VStack(alignment: .leading, spacing: 7) {
                Text(L10n.t("Watermark text"))
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(Theme.muted)

                if store.isPro {
                    TextField(L10n.t("e.g. @Qgg1688"), text: $wmText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Theme.fill))
                        .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(Theme.line, lineWidth: 1))
                        .onChange(of: wmText) { _, newValue in
                            if newValue.count > 40 {
                                wmText = String(newValue.prefix(40))
                            }
                            refreshPreview()
                        }
                } else {
                    Button {
                        paywallReason = .watermark
                        showPaywall = true
                    } label: {
                        HStack(spacing: 8) {
                            Text(watermark.displayText)
                                .font(.system(size: 15))
                                .foregroundStyle(Theme.ink2)
                            Spacer(minLength: 4)
                            Image(systemName: "lock.fill")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Theme.muted)
                            ProBadge()
                        }
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Theme.fill))
                    }
                    .buttonStyle(.plain)
                }
            }

            VStack(spacing: 2) {
                SliderRow(title: L10n.t("Opacity"), valueText: "\(Int(wmOpacity))%",
                          value: $wmOpacity, range: 5...60, step: 1, enabled: store.isPro) {
                    refreshPreview()
                }
                SliderRow(title: L10n.t("Density"), valueText: watermark.densityName,
                          value: densityBinding, range: 1...5, step: 1, enabled: store.isPro) {
                    refreshPreview()
                }
            }
            .opacity(store.isPro ? 1 : 0.55)
            .overlay {
                if !store.isPro {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            paywallReason = .watermark
                            showPaywall = true
                        }
                }
            }

            Button {
                handleClearTap()
            } label: {
                Text(clearArmed ? L10n.t("Tap again to clear") : L10n.t("Clear all marks"))
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(clearArmed ? Theme.danger : Theme.accentDeep)
                    .underline()
                    .padding(.vertical, 4)
            }
            .buttonStyle(.plain)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous).stroke(Theme.line2, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.07), radius: 16, y: 9)
    }

    // MARK: - 手势

    private func pixelPoint(_ location: CGPoint, in size: CGSize) -> CGPoint {
        let imgW = max(1, source.size.width)
        let imgH = max(1, source.size.height)
        let scale = min(size.width / imgW, size.height / imgH)
        let displayW = imgW * scale
        let displayH = imgH * scale
        let originX = (size.width - displayW) / 2
        let originY = (size.height - displayH) / 2
        let px = (location.x - originX) / max(0.0001, scale)
        let py = (location.y - originY) / max(0.0001, scale)
        return CGPoint(x: min(max(0, px), imgW), y: min(max(0, py), imgH))
    }

    private func handleDragChanged(_ location: CGPoint, in size: CGSize) {
        let point = pixelPoint(location, in: size)
        if dragStart == nil {
            dragStart = point
            draftOp = AnnOp(tool: tool, rect: .zero, points: [point])
        }
        guard var draft = draftOp else { return }
        if tool == .pen {
            if let last = draft.points.last {
                let dx = last.x - point.x
                let dy = last.y - point.y
                if dx * dx + dy * dy < 1.44 { return }
            }
            draft.points.append(point)
        } else if let start = dragStart {
            draft.rect = CGRect(x: min(start.x, point.x), y: min(start.y, point.y),
                                width: abs(point.x - start.x), height: abs(point.y - start.y))
        }
        draftOp = draft
        refreshPreview(drag: true)
    }

    private func handleDragEnded(_ location: CGPoint, in size: CGSize) {
        guard let draft = draftOp else { return }
        let point = pixelPoint(location, in: size)
        let start = dragStart
        draftOp = nil
        dragStart = nil
        disposeClearArm()
        if draft.tool == .pen {
            var finished = draft
            if let last = finished.points.last {
                let dx = last.x - point.x
                let dy = last.y - point.y
                if dx * dx + dy * dy >= 1.44 { finished.points.append(point) }
            }
            if !finished.points.isEmpty { ops.append(finished) }
        } else {
            var finished = draft
            if finished.rect.width < 1 || finished.rect.height < 1, let start {
                finished.rect = CGRect(x: min(start.x, point.x), y: min(start.y, point.y),
                                       width: abs(point.x - start.x), height: abs(point.y - start.y))
            }
            let minSize = max(6, source.size.width * 0.008)
            if finished.rect.width >= minSize && finished.rect.height >= minSize {
                ops.append(finished)
            }
        }
        refreshPreview()
    }

    private func selectSample(_ index: Int) {
        source = SampleArt.image(index)
        sampleIndex = index
        ops = []
        draftOp = nil
        dragStart = nil
        disposeClearArm()
        refreshPreview()
    }

    private func loadPicked(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task { @MainActor in
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                source = ImageUtil.normalized(image, maxSide: 2400)
                sampleIndex = nil
                ops = []
                draftOp = nil
                dragStart = nil
                pickerItem = nil
                refreshPreview()
            } else {
                pickerItem = nil
                toast.show(L10n.t("Couldn't read that image, try another"))
            }
        }
    }

    private func undo() {
        guard !ops.isEmpty else {
            toast.show(L10n.t("Nothing to undo"))
            return
        }
        ops.removeLast()
        disposeClearArm()
        Haptics.tap()
        refreshPreview()
        toast.show(L10n.t("Undone"))
    }

    private func handleClearTap() {
        if !clearArmed {
            clearArmed = true
            clearTask?.cancel()
            clearTask = Task { @MainActor in
                try? await Task.sleep(nanoseconds: 3_200_000_000)
                guard !Task.isCancelled else { return }
                clearArmed = false
            }
            return
        }
        disposeClearArm()
        ops.removeAll()
        draftOp = nil
        Haptics.success()
        refreshPreview()
        toast.show(L10n.t("All marks cleared"))
    }

    private func disposeClearArm() {
        clearTask?.cancel()
        clearArmed = false
    }

    private func refreshPreview(drag: Bool = false) {
        preview = AnnotateRenderer.render(source: source, ops: currentOps, watermark: watermark,
                                          previewLongSide: drag ? 800 : 1100)
    }

    private func export(share: Bool) {
        let image = AnnotateRenderer.render(source: source, ops: ops, watermark: watermark, previewLongSide: nil)
        if share {
            shareItems = ShareItems(items: [image])
            return
        }
        PhotoSaver.save([image]) { ok in
            if ok {
                Haptics.success()
                toast.show(L10n.f("PNG saved (%@×%@)", "\(Int(image.size.width))", "\(Int(image.size.height))"))
            } else {
                Haptics.warning()
                toast.show(L10n.t("Couldn't save to Photos. Check photo access in Settings."))
            }
        }
    }
}
