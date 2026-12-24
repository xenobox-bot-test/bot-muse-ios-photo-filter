import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoAddResultBoundaryTests: XCTestCase {
    private func model() -> PhotoLibraryModel {
        PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
    }

    func testDuplicatePhotoIsRejected() {
        let model = model()
        XCTAssertTrue(model.add(title: "사진", album: "앨범", tagsText: ""))
        XCTAssertFalse(model.add(title: "사진", album: "앨범", tagsText: ""))
        XCTAssertEqual(model.library.photos.count, 1)
    }

    func testSameTitleInAnotherAlbumIsAllowed() {
        let model = model()
        model.add(title: "사진", album: "앨범", tagsText: "")
        XCTAssertTrue(model.add(title: "사진", album: "다른 앨범", tagsText: ""))
    }

    func testDuplicateSetsError() {
        let model = model()
        model.add(title: "사진", album: "앨범", tagsText: "")
        model.add(title: "사진", album: "앨범", tagsText: "")
        XCTAssertEqual(model.errorMessage, "같은 제목의 사진이 이미 있어요")
    }
}
