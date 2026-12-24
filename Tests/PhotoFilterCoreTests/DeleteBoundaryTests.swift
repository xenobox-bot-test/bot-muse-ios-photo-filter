import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DeleteBoundaryTests: XCTestCase {
    func testDeletePresetReportsResult() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.save(name: "하나", settings: .identity)
        let preset = model.presets[0]
        XCTAssertTrue(model.delete(preset))
        XCTAssertFalse(model.delete(preset))
    }

    func testDeletePhotoReportsResult() {
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.add(title: "사진", album: "앨범", tagsText: "")
        let photo = model.library.photos[0]
        XCTAssertTrue(model.delete(photo))
        XCTAssertFalse(model.delete(photo))
    }

    func testDeleteMissingKeepsItems() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.save(name: "하나", settings: .identity)
        XCTAssertFalse(model.delete(CustomPreset(name: "둘", settings: .identity)))
        XCTAssertEqual(model.presets.count, 1)
    }
}
