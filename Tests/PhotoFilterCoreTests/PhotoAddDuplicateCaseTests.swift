import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoAddDuplicateCaseTests: XCTestCase {
    private func makeModel() -> PhotoLibraryModel {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("photos.json")
        return PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
    }

    func testAddRejectsTitleAndAlbumDifferingOnlyByCase() {
        let model = makeModel()
        XCTAssertTrue(model.add(title: "Oak", album: "Nature", tagsText: ""))
        XCTAssertFalse(model.add(title: "oak", album: "NATURE", tagsText: ""))
        XCTAssertEqual(model.library.photos.count, 1)
        XCTAssertEqual(model.errorMessage, "같은 제목의 사진이 이미 있어요")
    }

    func testAddAllowsSameTitleInDifferentAlbum() {
        let model = makeModel()
        XCTAssertTrue(model.add(title: "Oak", album: "Nature", tagsText: ""))
        XCTAssertTrue(model.add(title: "oak", album: "City", tagsText: ""))
        XCTAssertEqual(model.library.photos.count, 2)
    }

    func testAddRejectsDuplicateAfterTitleTruncation() {
        let model = makeModel()
        let storedTitle = String(repeating: "a", count: 120)
        XCTAssertTrue(model.add(title: storedTitle, album: "Nature", tagsText: ""))
        XCTAssertFalse(model.add(title: storedTitle + "b", album: "Nature", tagsText: ""))
        XCTAssertEqual(model.library.photos.count, 1)
    }
}
