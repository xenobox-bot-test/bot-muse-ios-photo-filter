import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoAlbumRenameTests: XCTestCase {
    private func makeStore() -> PhotoLibraryStore {
        PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json"))
    }

    func testRenameAlbumMovesEveryPhotoAndPersists() {
        let store = makeStore()
        let model = PhotoLibraryModel(store: store)
        model.add(title: "바다", album: "여행", tagsText: "여름")
        model.add(title: "산", album: "여행", tagsText: "")
        model.add(title: "도시", album: "일상", tagsText: "")
        XCTAssertEqual(model.renameAlbum(from: "여행", to: " 2026 여행 "), 2)
        XCTAssertEqual(model.library.albums, ["2026 여행", "일상"])
        XCTAssertEqual(model.photoCount(inAlbum: "2026 여행"), 2)
        XCTAssertEqual(PhotoLibraryModel(store: store).library.albums, ["2026 여행", "일상"])
        XCTAssertNil(model.errorMessage)
    }

    func testRenameAlbumRejectsEmptyAndUnknownAndSameName() {
        let model = PhotoLibraryModel(store: makeStore())
        model.add(title: "바다", album: "여행", tagsText: "")
        XCTAssertEqual(model.renameAlbum(from: "여행", to: "  "), 0)
        XCTAssertEqual(model.errorMessage, "새 앨범 이름을 입력해 주세요")
        XCTAssertEqual(model.renameAlbum(from: "없는 앨범", to: "새 앨범"), 0)
        XCTAssertEqual(model.errorMessage, "이름을 바꿀 앨범을 찾을 수 없어요")
        XCTAssertEqual(model.renameAlbum(from: "여행", to: "여행"), 0)
        XCTAssertEqual(model.errorMessage, "이미 그 앨범 이름이에요")
        XCTAssertEqual(model.library.albums, ["여행"])
    }

    func testRenameAlbumIntoExistingAlbumWithoutTitleCollisionMerges() {
        let model = PhotoLibraryModel(store: makeStore())
        model.add(title: "바다", album: "여행", tagsText: "")
        model.add(title: "도시", album: "일상", tagsText: "")
        XCTAssertEqual(model.renameAlbum(from: "여행", to: "일상"), 1)
        XCTAssertEqual(model.library.albums, ["일상"])
        XCTAssertEqual(model.photoCount(inAlbum: "일상"), 2)
    }

    func testRenameAlbumWithTitleCollisionLeavesEverythingUnchanged() {
        let model = PhotoLibraryModel(store: makeStore())
        model.add(title: "바다", album: "여행", tagsText: "")
        model.add(title: "바다", album: "일상", tagsText: "")
        XCTAssertEqual(model.renameAlbum(from: "여행", to: "일상"), 0)
        XCTAssertEqual(model.errorMessage, "옮길 앨범에 같은 제목의 사진이 이미 있어요")
        XCTAssertEqual(model.photoCount(inAlbum: "여행"), 1)
        XCTAssertEqual(model.photoCount(inAlbum: "일상"), 1)
    }

    func testRenameAlbumAllowsCaseOnlyChange() {
        let model = PhotoLibraryModel(store: makeStore())
        model.add(title: "Beach", album: "trip", tagsText: "")
        XCTAssertEqual(model.renameAlbum(from: "TRIP", to: "Trip"), 1)
        XCTAssertEqual(model.library.albums, ["Trip"])
    }
}
