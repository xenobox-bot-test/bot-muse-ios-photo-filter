import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoCountBoundaryTests: XCTestCase {
    private func makeModel(maxPhotoCount: Int) -> PhotoLibraryModel {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("json")
        return PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url), maxPhotoCount: maxPhotoCount)
    }

    func testPhotoBeyondLimitIsRejected() {
        let model = makeModel(maxPhotoCount: 2)
        XCTAssertTrue(model.add(title: "하나", album: "여행", tagsText: ""))
        XCTAssertTrue(model.add(title: "둘", album: "여행", tagsText: ""))
        XCTAssertFalse(model.add(title: "셋", album: "여행", tagsText: ""))
        XCTAssertEqual(model.library.photos.count, 2)
        XCTAssertEqual(model.errorMessage, "사진 정보는 최대 2개까지 저장할 수 있어요")
    }

    func testDeletingPhotoAllowsAddingAgainAtLimit() {
        let model = makeModel(maxPhotoCount: 1)
        XCTAssertTrue(model.add(title: "하나", album: "여행", tagsText: ""))
        model.delete(model.library.photos[0])
        XCTAssertTrue(model.add(title: "둘", album: "여행", tagsText: ""))
        XCTAssertEqual(model.library.photos.first?.title, "둘")
    }

    func testNonPositivePhotoLimitFallsBackToOne() {
        XCTAssertEqual(makeModel(maxPhotoCount: 0).maxPhotoCount, 1)
    }
}
