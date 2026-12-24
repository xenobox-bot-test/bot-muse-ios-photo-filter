import CoreImage
import Foundation
import PhotosUI
import SwiftUI

@MainActor
public final class PhotoSelectionModel: ObservableObject {
    @Published public private(set) var editor: PhotoEditorModel?
    @Published public private(set) var errorMessage: String?

    public let maxDataBytes: Int
    public var hasEditor: Bool { editor != nil }
    public var hasError: Bool { errorMessage != nil }
    public var hasEdits: Bool { editor?.hasEdits ?? false }

    public init(maxDataBytes: Int = 50_000_000) {
        self.maxDataBytes = min(max(1, maxDataBytes), 50_000_000)
    }

    @discardableResult
    public func load(data: Data) -> Bool {
        guard !data.isEmpty, data.count <= maxDataBytes, let image = CIImage(data: data) else {
            errorMessage = "이미지를 읽을 수 없어요"
            return false
        }
        editor = PhotoEditorModel(original: ImageMemoryPolicy().previewImage(image))
        errorMessage = nil
        return true
    }

    @discardableResult
    public func clear() -> Bool {
        guard editor != nil || errorMessage != nil else { return false }
        editor = nil
        errorMessage = nil
        return true
    }
}

@MainActor
public final class PresetIntensityModel: ObservableObject {
    @Published public private(set) var intensity: Double

    public init(intensity: Double = 1) {
        self.intensity = Self.clamped(intensity)
    }

    @discardableResult
    public func setIntensity(_ value: Double) -> Double {
        intensity = Self.clamped(value)
        return intensity
    }

    @discardableResult
    public func reset() -> Bool {
        guard intensity != 1 else { return false }
        intensity = 1
        return true
    }

    public var percentText: String { "\(Int((intensity * 100).rounded()))%" }

    private static func clamped(_ value: Double) -> Double {
        guard !value.isNaN else { return 0 }
        return min(max(value, 0), 1)
    }
}

@MainActor
public final class FavoritePresetModel: ObservableObject {
    @Published public private(set) var favorites: Set<FilterPreset> = []
    private let defaults: UserDefaults
    private let storageKey: String

    public init(defaults: UserDefaults = .standard, storageKey: String = "favorite-presets") {
        self.defaults = defaults
        self.storageKey = storageKey
        let rawValues = defaults.stringArray(forKey: storageKey) ?? []
        favorites = Set(rawValues.compactMap(FilterPreset.init(rawValue:)))
    }

    @discardableResult
    public func toggle(_ preset: FilterPreset) -> Bool {
        if favorites.contains(preset) {
            favorites.remove(preset)
            save()
            return false
        }
        favorites.insert(preset)
        save()
        return true
    }

    public func isFavorite(_ preset: FilterPreset) -> Bool { favorites.contains(preset) }

    private func save() {
        defaults.set(FilterPreset.allCases.filter { favorites.contains($0) }.map(\.rawValue), forKey: storageKey)
    }

    public var orderedPresets: [FilterPreset] {
        FilterPreset.allCases.filter { favorites.contains($0) } + FilterPreset.allCases.filter { !favorites.contains($0) }
    }
}

public struct PhotoFilterAppShell: View {
    @StateObject private var selection = PhotoSelectionModel()
    @StateObject private var customPresets = CustomPresetModel.applicationSupport()
    @StateObject private var photoLibrary = PhotoLibraryModel.applicationSupport()
    @State private var pickerItem: PhotosPickerItem?
    @StateObject private var presetIntensity = PresetIntensityModel()
    @StateObject private var favoritePresets = FavoritePresetModel()
    public let library: PhotoLibrary

    public init(library: PhotoLibrary = PhotoLibrary()) {
        self.library = library
    }

    public var body: some View {
        NavigationStack {
            VStack {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Label("사진 선택", systemImage: "photo")
                }
                if let errorMessage = selection.errorMessage {
                    ErrorMessageView(message: errorMessage)
                }
                if let editor = selection.editor {
                    PhotoEditorCanvas(model: editor)
                    HStack {
                        Text("필터 강도")
                        Slider(value: Binding(get: { presetIntensity.intensity }, set: { presetIntensity.setIntensity($0) }), in: 0...1)
                            .accessibilityLabel("필터 강도")
                            .accessibilityValue(presetIntensity.percentText)
                        Text(presetIntensity.percentText)
                        Button("강도 초기화") { presetIntensity.reset() }
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(favoritePresets.orderedPresets, id: \.self) { preset in
                                Button(favoritePresets.isFavorite(preset) ? "★ \(preset.displayName)" : preset.displayName) {
                                    editor.applyPreset(preset, intensity: presetIntensity.intensity)
                                }
                                Button(favoritePresets.isFavorite(preset) ? "즐겨찾기 해제" : "즐겨찾기") {
                                    favoritePresets.toggle(preset)
                                }
                            }
                        }
                    }
                    CustomPresetView(model: customPresets, editor: editor)
                } else {
                    PhotoLibraryManagerView(model: photoLibrary)
                }
            }
            .navigationTitle("사진 필터")
            .task(id: pickerItem) {
                guard let pickerItem else { return }
                if let data = try? await pickerItem.loadTransferable(type: Data.self) {
                    selection.load(data: data)
                }
            }
        }
    }
}
