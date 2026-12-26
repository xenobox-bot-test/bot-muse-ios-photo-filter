import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoPinTests: XCTestCase {
    private func makeStore() -> PhotoLibraryStore {
        PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json"))
    }

    func testPinMovesPhotoToTopOfAlbumAndSearchAndPersists() {
        let store = makeStore()
        let model = PhotoLibraryModel(store: store)
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: "여름"))
        XCTAssertTrue(model.add(title: "산", album: "여행", tagsText: "여름"))
        XCTAssertTrue(model.add(title: "강", album: "여행", tagsText: "여름"))
        XCTAssertTrue(model.togglePin(model.library.photos[2]))
        XCTAssertEqual(model.library.photos(album: "여행", tag: nil).map(\.title), ["강", "바다", "산"])
        XCTAssertEqual(model.library.search("여름").map(\.title), ["강", "바다", "산"])
        XCTAssertEqual(model.pinnedPhotoCount, 1)
        XCTAssertEqual(model.pinnedPhotoText, "고정한 사진 1개")
        let reloaded = PhotoLibraryModel(store: store)
        XCTAssertEqual(reloaded.library.photos(album: nil, tag: nil).map(\.title), ["강", "바다", "산"])
        XCTAssertTrue(reloaded.library.photos[2].isPinned)
    }

    func testUnpinRestoresOriginalOrderAndButtonTitles() {
        let model = PhotoLibraryModel(store: makeStore())
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: ""))
        XCTAssertTrue(model.add(title: "산", album: "여행", tagsText: ""))
        XCTAssertEqual(model.pinButtonTitle(for: model.library.photos[1]), "산 고정")
        XCTAssertTrue(model.togglePin(model.library.photos[1]))
        XCTAssertEqual(model.pinButtonTitle(for: model.library.photos[1]), "산 고정 해제")
        XCTAssertTrue(model.library.photos[1].accessibilitySummaryText.contains("고정됨"))
        XCTAssertTrue(model.togglePin(model.library.photos[1]))
        XCTAssertEqual(model.library.photos(album: nil, tag: nil).map(\.title), ["바다", "산"])
        XCTAssertEqual(model.pinnedPhotoCount, 0)
    }

    func testPinMissingPhotoFailsAndDuplicateIsNotPinned() {
        let model = PhotoLibraryModel(store: makeStore())
        XCTAssertFalse(model.togglePin(PhotoItem(title: "없음", album: "여행")))
        XCTAssertEqual(model.errorMessage, "고정할 사진을 찾을 수 없어요")
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: ""))
        XCTAssertTrue(model.togglePin(model.library.photos[0]))
        XCTAssertTrue(model.duplicate(model.library.photos[0]))
        XCTAssertTrue(model.library.photos[0].isPinned)
        XCTAssertFalse(model.library.photos[1].isPinned)
    }

    func testOldJSONWithoutPinFieldDecodesAsUnpinned() throws {
        let json = #"[{"title":"바다","album":"여행","tags":[],"rating":3}]"#
        let photos = try JSONDecoder().decode([PhotoItem].self, from: Data(json.utf8))
        XCTAssertEqual(photos.count, 1)
        XCTAssertFalse(photos[0].isPinned)
        XCTAssertEqual(photos[0].rating, 3)
    }
}
