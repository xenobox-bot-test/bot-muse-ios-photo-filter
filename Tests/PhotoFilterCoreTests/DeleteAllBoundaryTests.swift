import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DeleteAllBoundaryTests: XCTestCase {
    func testDeleteAllPresets() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.save(name: "하나", settings: .identity)
        XCTAssertEqual(model.deleteAll(), 1)
        XCTAssertEqual(model.presetCount, 0)
    }

    func testDeleteAllPhotos() {
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.add(title: "사진", album: "앨범", tagsText: "")
        XCTAssertEqual(model.deleteAll(), 1)
        XCTAssertEqual(model.photoCount, 0)
    }

    func testDeleteAllEmpty() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        XCTAssertEqual(model.deleteAll(), 0)
    }
}
