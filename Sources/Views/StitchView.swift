import PhotosUI
import SwiftUI
import UIKit

struct StitchView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var toast: ToastCenter

    @State private var items: [StitchItem] = [
        StitchItem(id: 1, image: SampleArt.music, name: "Music"),
        StitchItem(id: 2, image: SampleArt.weather, name: "Weather")
    ]
    @State private var nextId: Int = 3
    @State private var direction: StitchDirection = .vertical
    @State private var gapValue: Double = 12
    @State private var radiusValue: Double = 16
    @State private var backgroundHex: String = StitchCatalog.defaultBackground

    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var preview: UIImage?
    @State private var previewTask: Task<Void, Never>?

    @State private var shareItems: ShareItems?
    @State private var showPaywall = false
    @State private var paywallReason: ProReason = .general

    private var spec: StitchSpec {
        StitchSpec(direction: direction, gap: CGFloat(gapValue),
                   backgroundHex: backgroundHex, radius: CGFloat(radiusValue))
    }

    private var countText: String {
        store.isPro ? "\(items.count) · PRO ∞" : "\(items.count)/\(StitchCatalog.freeLimit)"
    }

    private var isLongVertical: Bool {
        guard let preview else { return false }
        return preview.size.height / max(1, preview.size.width) > 2.2
    }

    private let swatchColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                stage
                actionBar
                imagesCard
                optionsCard
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)
            .padding(.bottom, 26)
        }
        .onAppear { refreshPreview() }
        .onChange(of: pickerItems) { _, picks in loadPicked(picks) }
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

    @ViewBuilder
    private var stage: some View {
        VStack {
            if items.isEmpty {
                Text(L10n.t("No images yet. Tap “Add images” to pick several at once."))
                    .font(.system(size: 13.5))
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 26)
                    .padding(.horizontal, 14)
                    .frame(maxWidth: .infinity)
            } else if let preview {
                if isLongVertical {
                    ScrollView(.vertical, showsIndicators: true) {
                        Image(uiImage: preview)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .frame(maxHeight: 430)
                } else {
                    Image(uiImage: preview)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: 430)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            } else {
                ProgressView().frame(height: 220)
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
            .disabled(items.isEmpty)
            .opacity(items.isEmpty ? 0.45 : 1)
            ActionButton(title: L10n.t("Share"), icon: "square.and.arrow.up", kind: .outline) {
                export(share: true)
            }
            .frame(width: 108)
            .disabled(items.isEmpty)
            .opacity(items.isEmpty ? 0.45 : 1)
        }
    }

    // MARK: - 图片列表

    private var imagesCard: some View {
        SectionCard(title: L10n.t("Images"), trailing: countText) {
            FlowLayout(spacing: 8) {
                PhotosPicker(selection: $pickerItems, maxSelectionCount: nil, matching: .images) {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 14, weight: .semibold))
                        Text(L10n.t("Add images (multi-select)"))
                            .font(.system(size: 13.5, weight: .bold))
                    }
                    .padding(.horizontal, 13)
                    .frame(minHeight: 40)
                    .foregroundStyle(Theme.accentDeep)
                    .background(Capsule().fill(Theme.accentSoft))
                    .overlay(Capsule().stroke(Theme.accent.opacity(0.5), lineWidth: 1))
                }
                .buttonStyle(.plain)

                ChipButton(title: L10n.t("Load samples")) {
                    loadSamples()
                }
            }

            if !items.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 10) {
                        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                            thumbnail(item, index: index)
                        }
                    }
                    .padding(.top, 4)
                    .padding(.horizontal, 2)
                }
            }

            if !store.isPro && items.count >= StitchCatalog.freeLimit {
                NoteText(text: L10n.t("Free plan stitches up to 3 images · PRO → unlimited"))
            }
        }
    }

    private func thumbnail(_ item: StitchItem, index: Int) -> some View {
        VStack(spacing: 6) {
            ZStack(alignment: .topTrailing) {
                Image(uiImage: item.image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 104, height: 104)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                Button {
                    remove(at: index)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.black.opacity(0.62)))
                }
                .buttonStyle(.plain)
                .padding(4)
                .accessibilityLabel(L10n.t("Delete"))
            }
            HStack(spacing: 6) {
                moveButton(symbol: direction == .vertical ? "chevron.up" : "chevron.left",
                           label: L10n.t("Move earlier"), enabled: index > 0) {
                    move(from: index, delta: -1)
                }
                moveButton(symbol: direction == .vertical ? "chevron.down" : "chevron.right",
                           label: L10n.t("Move later"), enabled: index < items.count - 1) {
                    move(from: index, delta: 1)
                }
            }
        }
        .frame(width: 104)
    }

    private func moveButton(symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Theme.ink2)
                .frame(maxWidth: .infinity, minHeight: 36)
                .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Theme.fill))
                .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.32)
        .accessibilityLabel(label)
    }

    // MARK: - 方向 / 底色 / 滑杆

    private var optionsCard: some View {
        SectionCard(title: L10n.t("Stitch options")) {
            Text(L10n.t("Direction"))
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(Theme.muted)
            FlowLayout(spacing: 8) {
                ForEach(StitchDirection.allCases) { option in
                    ChipButton(title: L10n.t(option.titleKey), selected: direction == option) {
                        direction = option
                        schedulePreview()
                    }
                }
            }
            Text(L10n.t("Background color"))
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(Theme.muted)
            LazyVGrid(columns: swatchColumns, spacing: 8) {
                ForEach(StitchCatalog.solids) { solid in
                    SwatchButton(style: .solid(solid.id),
                                 selected: backgroundHex == solid.id,
                                 light: solid.isLight,
                                 label: L10n.t(solid.nameKey)) {
                        backgroundHex = solid.id
                        schedulePreview()
                    }
                }
            }
            VStack(spacing: 2) {
                SliderRow(title: L10n.t("Gap"), valueText: "\(Int(gapValue))px",
                          value: $gapValue, range: 0...40, step: 1) { schedulePreview() }
                SliderRow(title: L10n.t("Corner radius"), valueText: "\(Int(radiusValue))px",
                          value: $radiusValue, range: 0...48, step: 2) { schedulePreview() }
            }
            .padding(.top, 2)
        }
    }

    // MARK: - 动作

    private func loadSamples() {
        items = [
            StitchItem(id: nextId, image: SampleArt.music, name: "Music"),
            StitchItem(id: nextId + 1, image: SampleArt.weather, name: "Weather")
        ]
        nextId += 2
        toast.show(L10n.t("Samples loaded"))
        schedulePreview()
    }

    private func loadPicked(_ picks: [PhotosPickerItem]) {
        guard !picks.isEmpty else { return }
        let allowed = store.isPro ? picks.count : max(0, StitchCatalog.freeLimit - items.count)
        let accepted = Array(picks.prefix(allowed))
        let rejected = picks.count - accepted.count
        pickerItems = []
        guard !accepted.isEmpty else {
            if rejected > 0 && !store.isPro {
                paywallReason = .stitchLimit
                showPaywall = true
            }
            return
        }
        Task { @MainActor in
            var added: [StitchItem] = []
            var newId = nextId
            for pick in accepted {
                if let data = try? await pick.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    let normalized = ImageUtil.normalized(image, maxSide: 2400)
                    added.append(StitchItem(id: newId, image: normalized, name: "image-\(newId)"))
                    newId += 1
                }
            }
            nextId = newId
            items.append(contentsOf: added)
            if !added.isEmpty {
                toast.show(L10n.f("Added %@ image(s)", "\(added.count)"))
            }
            if rejected > 0 && !store.isPro {
                paywallReason = .stitchLimit
                showPaywall = true
            }
            schedulePreview()
        }
    }

    private func remove(at index: Int) {
        guard index >= 0, index < items.count else { return }
        Haptics.tap()
        items.remove(at: index)
        schedulePreview()
    }

    private func move(from index: Int, delta: Int) {
        let target = index + delta
        guard index >= 0, index < items.count, target >= 0, target < items.count else { return }
        items.swapAt(index, target)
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
        preview = StitchRenderer.render(items: items.map { $0.image }, spec: spec, export: false)
    }

    private func export(share: Bool) {
        guard let image = StitchRenderer.render(items: items.map { $0.image }, spec: spec, export: true) else {
            toast.show(L10n.t("Add some images first"))
            return
        }
        if share {
            shareItems = ShareItems(items: [image])
            return
        }
        PhotoSaver.save([image]) { ok in
            if ok {
                Haptics.success()
                toast.show(L10n.f("Long PNG saved (%@×%@)", "\(Int(image.size.width))", "\(Int(image.size.height))"))
            } else {
                Haptics.warning()
                toast.show(L10n.t("Couldn't save to Photos. Check photo access in Settings."))
            }
        }
    }
}
