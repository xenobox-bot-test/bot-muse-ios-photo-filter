import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ModelLimitBoundaryTests: XCTestCase {
    private func temporaryURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("json")
    }

    func testPresetLimitIsBounded() {
        XCTAssertEqual(CustomPresetModel(store: PresetStore(fileURL: temporaryURL()), maxPresetCount: Int.max).maxPresetCount, 100)
        XCTAssertEqual(CustomPresetModel(store: PresetStore(fileURL: temporaryURL()), maxPresetCount: 0).maxPresetCount, 1)
    }

    func testPhotoLimitIsBounded() {
        XCTAssertEqual(PhotoLibraryModel(store: PhotoLibraryStore(fileURL: temporaryURL()), maxPhotoCount: Int.max).maxPhotoCount, 1000)
        XCTAssertEqual(PhotoLibraryModel(store: PhotoLibraryStore(fileURL: temporaryURL()), maxPhotoCount: 0).maxPhotoCount, 1)
    }

    func testHistoryLimitIsBounded() {
        XCTAssertEqual(EditHistory(maxHistoryCount: Int.max).maxHistoryCount, 100)
        XCTAssertEqual(EditHistory(maxHistoryCount: 0).maxHistoryCount, 1)
    }
}
