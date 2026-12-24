import XCTest
@testable import PhotoFilterCore

@MainActor
final class LibraryErrorStateBoundaryTests: XCTestCase {
    func testPresetAndPhotoModelsExposeErrorState() {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let presets = CustomPresetModel(store: PresetStore(fileURL: directory.appendingPathComponent("presets.json")))
        let photos = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: directory.appendingPathComponent("photos.json")))
        XCTAssertFalse(presets.hasError)
        XCTAssertFalse(photos.hasError)
        XCTAssertFalse(presets.save(name: " ", settings: FilterSettings()))
        XCTAssertTrue(presets.hasError)
        XCTAssertTrue(presets.clearError())
        XCTAssertFalse(presets.hasError)
        XCTAssertFalse(photos.add(title: " ", album: " ", tagsText: ""))
        XCTAssertTrue(photos.hasError)
        XCTAssertTrue(photos.clearError())
        XCTAssertFalse(photos.hasError)
    }
}
