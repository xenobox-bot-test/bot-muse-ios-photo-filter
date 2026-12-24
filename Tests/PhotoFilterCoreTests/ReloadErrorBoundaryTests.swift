import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ReloadErrorBoundaryTests: XCTestCase {
    func testClearPresetError() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.save(name: " ", settings: .identity)
        XCTAssertTrue(model.clearError())
        XCTAssertNil(model.errorMessage)
    }

    func testClearPhotoError() {
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.add(title: " ", album: "앨범", tagsText: "")
        XCTAssertTrue(model.clearError())
    }

    func testClearMissingError() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        XCTAssertFalse(model.clearError())
    }
}
