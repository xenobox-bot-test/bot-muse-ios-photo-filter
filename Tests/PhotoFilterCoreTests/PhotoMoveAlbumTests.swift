import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoMoveAlbumTests: XCTestCase {
    private func makeStore() -> PhotoLibraryStore {
        PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json"))
    }

    func testMovePersistsNewAlbum() {
        let store = makeStore()
        let model = PhotoLibraryModel(store: store)
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: "여름"))
        XCTAssertTrue(model.move(model.library.photos[0], toAlbum: "  가족  "))
        XCTAssertEqual(model.library.photos[0].album, "가족")
        XCTAssertEqual(PhotoLibraryModel(store: store).library.photos[0].album, "가족")
        XCTAssertNil(model.errorMessage)
    }

    func testMoveRejectsEmptyAndSameAlbum() {
        let model = PhotoLibraryModel(store: makeStore())
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: ""))
        XCTAssertFalse(model.move(model.library.photos[0], toAlbum: "   "))
        XCTAssertEqual(model.errorMessage, "옮길 앨범을 입력해 주세요")
        XCTAssertFalse(model.move(model.library.photos[0], toAlbum: "여행"))
        XCTAssertEqual(model.errorMessage, "이미 그 앨범에 있어요")
        XCTAssertEqual(model.library.photos[0].album, "여행")
    }

    func testMoveRejectsDuplicateTitleInDestination() {
        let model = PhotoLibraryModel(store: makeStore())
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: ""))
        XCTAssertTrue(model.add(title: "바다", album: "가족", tagsText: ""))
        let moving = model.library.photos[0]
        XCTAssertFalse(model.move(moving, toAlbum: "가족"))
        XCTAssertEqual(model.errorMessage, "옮길 앨범에 같은 제목의 사진이 이미 있어요")
        XCTAssertEqual(model.library.photos[0].album, "여행")
    }

    func testMoveUnknownPhotoReportsError() {
        let model = PhotoLibraryModel(store: makeStore())
        let unknown = PhotoItem(title: "없는 사진", album: "여행", tags: [])
        XCTAssertFalse(model.move(unknown, toAlbum: "가족"))
        XCTAssertEqual(model.errorMessage, "옮길 사진을 찾을 수 없어요")
    }
}
