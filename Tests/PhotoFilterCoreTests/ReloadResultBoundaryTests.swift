import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ReloadResultBoundaryTests: XCTestCase {
    func testPresetCounts() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)), maxPresetCount: 2)
        model.save(name: "하나", settings: .identity)
        XCTAssertEqual(model.presetCount, 1)
        XCTAssertEqual(model.remainingPresetCount, 1)
    }

    func testPhotoCounts() {
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)), maxPhotoCount: 2)
        model.add(title: "사진", album: "앨범", tagsText: "")
        XCTAssertEqual(model.photoCount, 1)
        XCTAssertEqual(model.remainingPhotoCount, 1)
    }

    func testCountsAfterReload() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        try PresetStore(fileURL: url).save([CustomPreset(name: "하나", settings: .identity)])
        model.reload()
        XCTAssertEqual(model.presetCount, 1)
    }
}
