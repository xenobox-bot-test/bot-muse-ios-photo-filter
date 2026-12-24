import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoAddBoundaryTests: XCTestCase {
    private func model() -> PhotoLibraryModel {
        PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
    }

    func testWhitespaceOnlyInputIsRejected() {
        let model = model()
        XCTAssertFalse(model.add(title: " \n", album: "앨범", tagsText: ""))
        XCTAssertEqual(model.errorMessage, "제목과 앨범을 입력해 주세요")
    }

    func testLongInputIsBounded() {
        let model = model()
        XCTAssertTrue(model.add(title: String(repeating: "제", count: 501), album: String(repeating: "앨", count: 501), tagsText: ""))
        XCTAssertEqual(model.library.photos.first?.title.count, 120)
        XCTAssertEqual(model.library.photos.first?.album.count, 80)
    }

    func testInputIsTrimmed() {
        let model = model()
        XCTAssertTrue(model.add(title: " 사진 ", album: " 앨범 ", tagsText: ""))
        XCTAssertEqual(model.library.photos.first?.title, "사진")
        XCTAssertEqual(model.library.photos.first?.album, "앨범")
    }
}
