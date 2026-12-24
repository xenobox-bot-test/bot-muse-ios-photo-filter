import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ReloadBoundaryTests: XCTestCase {
    func testPresetReloadReportsSuccess() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        model.save(name: "하나", settings: .identity)
        try PresetStore(fileURL: url).save([CustomPreset(name: "둘", settings: .identity)])
        XCTAssertTrue(model.reload())
        XCTAssertEqual(model.presets.map(\.name), ["둘"])
    }

    func testPhotoReloadReportsSuccess() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        try PhotoLibraryStore(fileURL: url).save([PhotoItem(title: "사진", album: "앨범")])
        XCTAssertTrue(model.reload())
        XCTAssertEqual(model.library.photos.map(\.title), ["사진"])
    }

    func testCorruptedReloadReportsFailure() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        try Data("broken".utf8).write(to: url)
        XCTAssertFalse(model.reload())
        XCTAssertEqual(model.errorMessage, "사진 목록을 읽을 수 없어요")
    }
}
