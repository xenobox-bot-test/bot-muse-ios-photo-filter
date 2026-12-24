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

public struct PhotoFilterAppShell: View {
    @StateObject private var selection = PhotoSelectionModel()
    @StateObject private var customPresets = CustomPresetModel.applicationSupport()
    @StateObject private var photoLibrary = PhotoLibraryModel.applicationSupport()
    @State private var pickerItem: PhotosPickerItem?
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
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(FilterPreset.allCases, id: \.self) { preset in
                                Button(preset.displayName) {
                                    editor.applyPreset(preset)
                                }
                                Button("\(preset.displayName) 절반") {
                                    editor.applyPreset(preset, intensity: 0.5)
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
