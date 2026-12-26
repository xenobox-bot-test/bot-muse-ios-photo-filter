import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoArchiveTests: XCTestCase {
    private func makeStore() -> PhotoLibraryStore {
        PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json"))
    }

    func testArchiveHidesFromSearchAndAlbumFilterUntilRestored() {
        let model = PhotoLibraryModel(store: makeStore())
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: "여름"))
        XCTAssertTrue(model.add(title: "산", album: "여행", tagsText: "여름"))
        XCTAssertTrue(model.toggleArchive(model.library.photos[0]))
        XCTAssertEqual(model.archivedPhotoCount, 1)
        XCTAssertEqual(model.activePhotoCount, 1)
        XCTAssertEqual(model.archivedPhotoText, "보관한 사진 1개")
        XCTAssertEqual(model.library.search("바다").map(\.title), [])
        XCTAssertEqual(model.library.search("바다", includeArchived: true).map(\.title), ["바다"])
        XCTAssertEqual(model.library.search("").map(\.title), ["산"])
        XCTAssertEqual(model.library.photos(album: "여행", tag: "여름").map(\.title), ["산"])
        XCTAssertEqual(model.library.photos(album: "여행", tag: "여름", includeArchived: true).map(\.title), ["바다", "산"])
        XCTAssertEqual(model.library.archivedPhotos.map(\.title), ["바다"])
        XCTAssertEqual(model.archiveButtonTitle(for: model.library.photos[0]), "바다 복원")
        XCTAssertTrue(model.library.photos[0].accessibilitySummaryText.contains("보관됨"))
        XCTAssertTrue(model.toggleArchive(model.library.photos[0]))
        XCTAssertEqual(model.library.search("바다").map(\.title), ["바다"])
        XCTAssertEqual(model.archiveButtonTitle(for: model.library.photos[0]), "바다 보관")
    }

    func testArchivePersistsAndMissingPhotoFails() {
        let store = makeStore()
        let model = PhotoLibraryModel(store: store)
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: ""))
        XCTAssertTrue(model.toggleArchive(model.library.photos[0]))
        let reloaded = PhotoLibraryModel(store: store)
        XCTAssertTrue(reloaded.library.photos[0].isArchived)
        XCTAssertFalse(model.toggleArchive(PhotoItem(title: "없음", album: "여행")))
        XCTAssertEqual(model.errorMessage, "보관할 사진을 찾을 수 없어요")
    }

    func testOldJSONWithoutArchiveFieldDecodesAsActive() throws {
        let json = #"[{"title":"바다","album":"여행","tags":["여름"],"rating":3,"isPinned":true}]"#
        let photos = try JSONDecoder().decode([PhotoItem].self, from: Data(json.utf8))
        XCTAssertEqual(photos.count, 1)
        XCTAssertFalse(photos[0].isArchived)
        XCTAssertTrue(photos[0].isPinned)
        let encoded = try JSONEncoder().encode([PhotoItem(title: "산", album: "여행", isArchived: true)])
        let decoded = try JSONDecoder().decode([PhotoItem].self, from: encoded)
        XCTAssertTrue(decoded[0].isArchived)
    }

    func testDuplicateOfArchivedPhotoIsVisibleCopy() {
        let model = PhotoLibraryModel(store: makeStore())
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: "여름"))
        XCTAssertTrue(model.toggleArchive(model.library.photos[0]))
        XCTAssertTrue(model.duplicate(model.library.photos[0]))
        XCTAssertEqual(model.library.photos.map(\.title), ["바다", "바다 복사본"])
        XCTAssertFalse(model.library.photos[1].isArchived)
        XCTAssertEqual(model.library.search("바다").map(\.title), ["바다 복사본"])
    }
}
