import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoLibraryModelTests: XCTestCase {
    private func makeStore() -> PhotoLibraryStore {
        PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json"))
    }

    func testAddPersistsNormalizedMetadata() {
        let store = makeStore()
        let model = PhotoLibraryModel(store: store)
        XCTAssertTrue(model.add(title: " 바다 ", album: " 여행 ", tagsText: "여름, 바다, 여름"))
        let reloaded = PhotoLibraryModel(store: store)
        XCTAssertEqual(reloaded.library.photos.first?.title, "바다")
        XCTAssertEqual(reloaded.library.photos.first?.album, "여행")
        XCTAssertEqual(reloaded.library.photos.first?.tags, ["바다", "여름"])
    }

    func testMissingTitleOrAlbumIsRejected() {
        let model = PhotoLibraryModel(store: makeStore())
        XCTAssertFalse(model.add(title: "", album: "여행", tagsText: ""))
        XCTAssertFalse(model.add(title: "바다", album: " ", tagsText: ""))
        XCTAssertTrue(model.library.photos.isEmpty)
    }

    func testDeletePersists() {
        let store = makeStore()
        let model = PhotoLibraryModel(store: store)
        model.add(title: "도시", album: "일상", tagsText: "밤")
        model.delete(model.library.photos[0])
        XCTAssertTrue(PhotoLibraryModel(store: store).library.photos.isEmpty)
    }
}
