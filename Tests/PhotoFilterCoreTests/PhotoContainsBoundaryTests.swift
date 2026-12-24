import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoContainsBoundaryTests: XCTestCase {
    private func model() -> PhotoLibraryModel {
        PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
    }

    func testContainsAddedPhoto() {
        let model = model()
        model.add(title: "사진", album: "앨범", tagsText: "")
        XCTAssertTrue(model.contains(title: " 사진 ", album: " 앨범 "))
    }

    func testContainsMissingPhoto() {
        XCTAssertFalse(model().contains(title: "사진", album: "앨범"))
    }

    func testContainsDifferentAlbum() {
        let model = model()
        model.add(title: "사진", album: "앨범", tagsText: "")
        XCTAssertFalse(model.contains(title: "사진", album: "다른 앨범"))
    }
}
