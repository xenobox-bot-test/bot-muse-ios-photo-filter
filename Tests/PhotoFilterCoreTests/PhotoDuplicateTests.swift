import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoDuplicateTests: XCTestCase {
    private func makeStore() -> PhotoLibraryStore {
        PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json"))
    }

    func testDuplicateKeepsMetadataInsertsAfterOriginalAndPersists() {
        let store = makeStore()
        let model = PhotoLibraryModel(store: store)
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: "여름, 파랑"))
        XCTAssertTrue(model.add(title: "산", album: "여행", tagsText: ""))
        XCTAssertTrue(model.setRating(model.library.photos[0], rating: 4))
        XCTAssertTrue(model.duplicate(model.library.photos[0]))
        XCTAssertEqual(model.library.photos.map(\.title), ["바다", "바다 복사본", "산"])
        XCTAssertEqual(model.library.photos[1].tags, ["여름", "파랑"].sorted())
        XCTAssertEqual(model.library.photos[1].rating, 4)
        XCTAssertNotEqual(model.library.photos[0].id, model.library.photos[1].id)
        XCTAssertEqual(PhotoLibraryModel(store: store).library.photos.map(\.title), ["바다", "바다 복사본", "산"])
        XCTAssertEqual(model.duplicateButtonTitle(for: model.library.photos[0]), "바다 복제")
    }

    func testDuplicateNumbersRepeatedCopiesWithinAlbumOnly() {
        let model = PhotoLibraryModel(store: makeStore())
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: ""))
        XCTAssertTrue(model.add(title: "바다 복사본", album: "다른 앨범", tagsText: ""))
        XCTAssertTrue(model.duplicate(model.library.photos[0]))
        XCTAssertTrue(model.duplicate(model.library.photos[0]))
        XCTAssertEqual(model.library.photos.map(\.title), ["바다", "바다 복사본 2", "바다 복사본", "바다 복사본"])
    }

    func testDuplicateRejectsMissingPhotoAndFullLibrary() {
        let model = PhotoLibraryModel(store: makeStore(), maxPhotoCount: 1)
        XCTAssertFalse(model.duplicate(PhotoItem(title: "없음", album: "여행")))
        XCTAssertEqual(model.errorMessage, "복제할 사진을 찾을 수 없어요")
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: ""))
        XCTAssertFalse(model.duplicate(model.library.photos[0]))
        XCTAssertEqual(model.library.photos.count, 1)
        XCTAssertNotNil(model.errorMessage)
    }

    func testDuplicateLongTitleStaysWithinLimit() {
        let model = PhotoLibraryModel(store: makeStore())
        XCTAssertTrue(model.add(title: String(repeating: "가", count: 120), album: "여행", tagsText: ""))
        XCTAssertTrue(model.duplicate(model.library.photos[0]))
        XCTAssertLessThanOrEqual(model.library.photos[1].title.count, 120)
        XCTAssertTrue(model.library.photos[1].title.hasSuffix(" 복사본"))
    }
}
