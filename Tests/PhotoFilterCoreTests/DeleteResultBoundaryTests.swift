import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DeleteResultBoundaryTests: XCTestCase {
    func testDeletePresetByName() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.save(name: "Warm", settings: .identity)
        XCTAssertTrue(model.delete(name: " warm "))
        XCTAssertTrue(model.presets.isEmpty)
    }

    func testDeletePhotoByTitleAndAlbum() {
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.add(title: "사진", album: "앨범", tagsText: "")
        XCTAssertTrue(model.delete(title: "사진", album: "앨범"))
        XCTAssertTrue(model.library.photos.isEmpty)
    }

    func testDeleteMissingByName() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        XCTAssertFalse(model.delete(name: "없음"))
    }
}
