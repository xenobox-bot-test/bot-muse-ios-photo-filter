import Foundation
import XCTest
@testable import PhotoFilterCore

final class ExportedURLBoundaryTests: XCTestCase {
    func testFileURLIsShareable() {
        let photo = ExportedPhoto(url: URL(fileURLWithPath: "/tmp/photo.png"), formatName: "PNG", byteCount: 1)
        XCTAssertTrue(photo.isShareableFile)
        XCTAssertEqual(photo.fileName, "photo.png")
    }

    func testRemoteURLIsNotShareable() throws {
        let photo = ExportedPhoto(url: try XCTUnwrap(URL(string: "https://example.com/photo.png")), formatName: "PNG", byteCount: 1)
        XCTAssertFalse(photo.isShareableFile)
    }

    func testRootFileNameFallsBack() {
        let photo = ExportedPhoto(url: URL(fileURLWithPath: "/"), formatName: "PNG", byteCount: 1)
        XCTAssertEqual(photo.fileName, "photo-filter")
    }
}
