import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoLibraryCoverageTests: XCTestCase {
    func testCorruptedLibraryFileShowsError() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: url)
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        XCTAssertTrue(model.library.photos.isEmpty)
        XCTAssertNotNil(model.errorMessage)
    }

    func testEmptyTagPartsAreIgnored() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json")
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        XCTAssertTrue(model.add(title: "숲", album: "여행", tagsText: " , 초록, ,"))
        XCTAssertEqual(model.library.photos.first?.tags, ["초록"])
    }

    func testDeletingUnknownPhotoKeepsLibrary() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photos.json")
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        model.add(title: "강", album: "여행", tagsText: "물")
        model.delete(PhotoItem(title: "없는 사진", album: "여행"))
        XCTAssertEqual(model.library.photos.map(\.title), ["강"])
    }
}
