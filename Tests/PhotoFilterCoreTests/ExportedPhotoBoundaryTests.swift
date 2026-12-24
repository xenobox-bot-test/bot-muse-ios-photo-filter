import Foundation
import XCTest
@testable import PhotoFilterCore

final class ExportedPhotoBoundaryTests: XCTestCase {
    private let url = URL(fileURLWithPath: "/tmp/photo.png")

    func testEmptyFormatNameFallsBack() {
        XCTAssertEqual(ExportedPhoto(url: url, formatName: "  ", byteCount: 1).formatName, "이미지")
    }

    func testFormatNameIsTrimmedAndBounded() {
        let photo = ExportedPhoto(url: url, formatName: "  " + String(repeating: "P", count: 40), byteCount: 1)
        XCTAssertEqual(photo.formatName.count, 20)
    }

    func testNegativeByteCountBecomesZero() {
        XCTAssertEqual(ExportedPhoto(url: url, formatName: "PNG", byteCount: -1).byteCount, 0)
    }
}
