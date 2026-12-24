import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class TagInputBoundaryTests: XCTestCase {
    private func model() -> PhotoLibraryModel {
        PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
    }

    func testTagSeparatorsAreAccepted() {
        let model = model()
        XCTAssertTrue(model.add(title: "사진", album: "앨범", tagsText: "바다; 하늘\n노을"))
        XCTAssertEqual(model.library.photos.first?.tags, ["노을", "바다", "하늘"])
    }

    func testEmptyTagPartsAreIgnored() {
        let model = model()
        XCTAssertTrue(model.add(title: "사진", album: "앨범", tagsText: ", ; \n 바다,,"))
        XCTAssertEqual(model.library.photos.first?.tags, ["바다"])
    }

    func testLongTagInputIsBounded() {
        let model = model()
        XCTAssertTrue(model.add(title: "사진", album: "앨범", tagsText: String(repeating: "가", count: 1001)))
        XCTAssertEqual(model.library.photos.first?.tags.first?.count, 40)
    }
}
