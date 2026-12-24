import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RenameBoundaryTests: XCTestCase {
    func testRenamePresetPreservesSettingsAndPersists() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        let settings = FilterSettings(exposure: 0.5, contrast: 1.2, saturation: 0.8)
        XCTAssertTrue(model.save(name: "따뜻함", settings: settings))
        let preset = model.presets[0]
        XCTAssertTrue(model.rename(preset, to: "  저녁 빛  "))
        XCTAssertEqual(model.presets[0].id, preset.id)
        XCTAssertEqual(model.presets[0].name, "저녁 빛")
        XCTAssertEqual(model.presets[0].settings, settings)
        let reloaded = CustomPresetModel(store: PresetStore(fileURL: url))
        XCTAssertEqual(reloaded.presets.map(\.name), ["저녁 빛"])
    }

    func testRenamePresetRejectsDuplicateEmptyAndMissing() {
        let model = CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.save(name: "하나", settings: .identity)
        model.save(name: "둘", settings: .identity)
        XCTAssertFalse(model.rename(name: "하나", to: "둘"))
        XCTAssertFalse(model.rename(name: "하나", to: "   "))
        XCTAssertFalse(model.rename(name: "없는 이름", to: "셋"))
        XCTAssertFalse(model.rename(name: "하나", to: "하나"))
        XCTAssertEqual(model.presets.map(\.name), ["하나", "둘"])
    }

    func testRenamePhotoPreservesAlbumTagsAndPersists() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: "여름, 파도"))
        let photo = model.library.photos[0]
        XCTAssertTrue(model.rename(photo, to: "  노을 바다  "))
        XCTAssertEqual(model.library.photos[0].id, photo.id)
        XCTAssertEqual(model.library.photos[0].title, "노을 바다")
        XCTAssertEqual(model.library.photos[0].album, "여행")
        XCTAssertEqual(model.library.photos[0].tags, photo.tags)
        let reloaded = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        XCTAssertEqual(reloaded.library.photos.map(\.title), ["노을 바다"])
    }

    func testRenamePhotoRejectsSameAlbumDuplicateButAllowsOtherAlbumTitle() {
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        model.add(title: "바다", album: "여행", tagsText: "")
        model.add(title: "산", album: "여행", tagsText: "")
        model.add(title: "도시", album: "일상", tagsText: "")
        XCTAssertFalse(model.rename(title: "바다", album: "여행", to: "산"))
        XCTAssertFalse(model.rename(title: "바다", album: "여행", to: "  "))
        XCTAssertFalse(model.rename(title: "없는 사진", album: "여행", to: "강"))
        XCTAssertTrue(model.rename(title: "바다", album: "여행", to: "도시"))
        XCTAssertEqual(model.library.photos.map(\.title), ["도시", "산", "도시"])
    }
}
