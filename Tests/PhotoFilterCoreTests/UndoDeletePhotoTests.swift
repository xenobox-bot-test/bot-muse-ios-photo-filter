import XCTest
@testable import PhotoFilterCore

@MainActor
final class UndoDeletePhotoTests: XCTestCase {
    private func makeStore() -> PhotoLibraryStore {
        PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json"))
    }

    func testUndoDeleteRestoresPhotoAtOriginalPositionWithMetadata() {
        let store = makeStore()
        let model = PhotoLibraryModel(store: store)
        model.add(title: "바다", album: "여행", tagsText: "여름")
        model.add(title: "도시", album: "일상", tagsText: "밤")
        model.setRating(model.library.photos[0], rating: 4)
        model.togglePin(model.library.photos[0])
        let deleted = model.library.photos[0]

        XCTAssertTrue(model.delete(deleted))
        XCTAssertTrue(model.canUndoDelete)
        XCTAssertEqual(model.lastDeletedText, "바다 사진을 삭제했어요")
        XCTAssertEqual(model.undoDeleteButtonTitle, "바다 삭제 취소")
        XCTAssertEqual(model.library.photos.map(\.title), ["도시"])

        XCTAssertTrue(model.undoDelete())
        XCTAssertFalse(model.canUndoDelete)
        XCTAssertEqual(model.library.photos.map(\.title), ["바다", "도시"])
        XCTAssertEqual(model.library.photos[0].id, deleted.id)
        XCTAssertEqual(model.library.photos[0].tags, ["여름"])
        XCTAssertEqual(model.library.photos[0].rating, 4)
        XCTAssertTrue(model.library.photos[0].isPinned)
        XCTAssertEqual(PhotoLibraryModel(store: store).library.photos.map(\.title), ["바다", "도시"])
        XCTAssertFalse(model.undoDelete())
    }

    func testDismissUndoDeleteKeepsPhotoDeleted() {
        let model = PhotoLibraryModel(store: makeStore())
        model.add(title: "바다", album: "여행", tagsText: "")
        XCTAssertTrue(model.delete(model.library.photos[0]))
        XCTAssertTrue(model.dismissUndoDelete())
        XCTAssertFalse(model.canUndoDelete)
        XCTAssertFalse(model.undoDelete())
        XCTAssertTrue(model.library.photos.isEmpty)
    }

    func testUndoDeleteRejectsDuplicateAddedAfterDeletion() {
        let model = PhotoLibraryModel(store: makeStore())
        model.add(title: "바다", album: "여행", tagsText: "")
        XCTAssertTrue(model.delete(model.library.photos[0]))
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: "새 사진"))
        XCTAssertFalse(model.undoDelete())
        XCTAssertEqual(model.library.photos.count, 1)
        XCTAssertEqual(model.library.photos[0].tags, ["새 사진"])
    }

    func testDeleteAllClearsUndoDelete() {
        let model = PhotoLibraryModel(store: makeStore())
        model.add(title: "바다", album: "여행", tagsText: "")
        model.add(title: "도시", album: "일상", tagsText: "")
        XCTAssertTrue(model.delete(model.library.photos[0]))
        XCTAssertEqual(model.deleteAll(), 1)
        XCTAssertFalse(model.canUndoDelete)
        XCTAssertFalse(model.undoDelete())
    }
}
