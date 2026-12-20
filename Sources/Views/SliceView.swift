import PhotosUI
import SwiftUI
import UIKit

struct SliceView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var toast: ToastCenter

    @State private var source: UIImage = SampleArt.weather
    @State private var sampleIndex: Int? = 1
    @State private var mode: SliceMode = .grid3x3
    @State private var preview: UIImage?
    @State private var tiles: [UIImage] = []
    @State private var done = false

    @State private var pickerItem: PhotosPickerItem?
    @State private var shareItems: ShareItems?
    @State private var showPaywall = false
    @State private var paywallReason: ProReason = .general

    private var sizeInfo: String {
        let tile = SliceRenderer.tileSize(source: source.size, mode: mode)
        return "\(Int(source.size.width))×\(Int(source.size.height)) → \(Int(tile.width))×\(Int(tile.height))"
    }

    private let resultColumns = [GridItem(.adaptive(minimum: 104), spacing: 10)]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                stage
                actionBar
                modeCard
                if done && !tiles.isEmpty {
                    resultCard
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)
            .padding(.bottom, 26)
        }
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
                ProgressView().frame(height: 220)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Theme.stage))
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            ActionButton(title: L10n.t("Slice now"), icon: "scissors", kind: .primary) {
                sliceNow()
            }
        }
    }

    // MARK: - 切片方式

    private var modeCard: some View {
        SectionCard(title: L10n.t("Slice layout"), trailing: sizeInfo) {
            FlowLayout(spacing: 8) {
                ForEach(SliceMode.allCases) { option in
                    ChipButton(title: L10n.t(option.titleKey), selected: mode == option) {
                        chooseMode(option)
                    }
                }
            }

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
                ChipButton(title: L10n.t("Sample · Weather"), selected: sampleIndex == 1) { selectSample(1) }
                ChipButton(title: L10n.t("Sample · Order"), selected: sampleIndex == 2) { selectSample(2) }
            }

            NoteText(text: L10n.t("Dashed lines show where the image will be cut."))
        }
    }

    // MARK: - 切片结果

    private var resultCard: some View {
        SectionCard(title: L10n.t("Slices · tap any to save"),
                    trailing: L10n.f("%@ slices", "\(tiles.count)")) {
            LazyVGrid(columns: resultColumns, spacing: 10) {
                ForEach(Array(tiles.enumerated()), id: \.offset) { index, tile in
                    tileView(tile, index: index)
                }
            }

            ActionButton(title: L10n.t("Save all slices to Photos"),
                         icon: "square.and.arrow.down.on.square",
                         kind: store.isPro ? .primary : .outline,
                         height: 44, fontSize: 14) {
                if store.isPro {
                    saveAll()
                } else {
                    paywallReason = .batchExport
                    showPaywall = true
                }
            }
            .padding(.top, 2)

            if !store.isPro {
                NoteText(text: L10n.t("Free plan saves slices one by one · PRO adds one-tap batch export"))
            }
        }
    }

    private func tileView(_ tile: UIImage, index: Int) -> some View {
        VStack(spacing: 6) {
            ZStack(alignment: .topTrailing) {
                Button {
                    saveSingle(tile, index: index)
                } label: {
                    VStack(spacing: 6) {
                        Image(uiImage: tile)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 88)
                            .padding(6)
                            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.card))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("#\(index + 1)")
                                .font(.system(size: 12.5, weight: .heavy))
                                .foregroundStyle(Theme.ink)
                            Spacer(minLength: 2)
                            Text("\(Int(tile.size.width))×\(Int(tile.size.height))")
                                .font(Theme.mono(10.5))
                                .foregroundStyle(Theme.muted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        Text(L10n.t("Save PNG"))
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundStyle(Theme.accentDeep)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Button {
                    shareItems = ShareItems(items: [tile])
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.ink2)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Theme.card).shadow(color: Color.black.opacity(0.10), radius: 3, y: 1))
                }
                .buttonStyle(.plain)
                .padding(4)
                .accessibilityLabel(L10n.t("Share"))
            }
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.fill))
    }

    // MARK: - 动作

    private func selectSample(_ index: Int) {
        source = SampleArt.image(index)
        sampleIndex = index
        done = false
        tiles = []
        refreshPreview()
    }

    private func loadPicked(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task { @MainActor in
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                source = ImageUtil.normalized(image, maxSide: 2400)
                sampleIndex = nil
                done = false
                tiles = []
                pickerItem = nil
                refreshPreview()
            } else {
                pickerItem = nil
                toast.show(L10n.t("Couldn't read that image, try another"))
            }
        }
    }

    private func chooseMode(_ option: SliceMode) {
        guard option != mode else { return }
        mode = option
        refreshPreview()
        if done {
            sliceNow(silent: true)
        }
    }

    private func refreshPreview() {
        preview = SliceRenderer.preview(source: source, mode: mode)
    }

    private func sliceNow(silent: Bool = false) {
        tiles = SliceRenderer.slice(source: source, mode: mode)
        done = true
        if !silent {
            Haptics.success()
            toast.show(L10n.f("Sliced into %@ images — tap any to save", "\(tiles.count)"))
        }
    }

    private func saveSingle(_ tile: UIImage, index: Int) {
        PhotoSaver.save([tile]) { ok in
            if ok {
                Haptics.success()
                toast.show(L10n.f("Slice #%@ saved", "\(index + 1)"))
            } else {
                Haptics.warning()
                toast.show(L10n.t("Couldn't save to Photos. Check photo access in Settings."))
            }
        }
    }

    private func saveAll() {
        let batch = tiles
        guard !batch.isEmpty else { return }
        PhotoSaver.save(batch) { ok in
            if ok {
                Haptics.success()
                toast.show(L10n.f("%@ slices saved to Photos", "\(batch.count)"))
            } else {
                Haptics.warning()
                toast.show(L10n.t("Couldn't save to Photos. Check photo access in Settings."))
            }
        }
    }
}
