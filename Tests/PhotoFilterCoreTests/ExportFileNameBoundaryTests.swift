import XCTest
@testable import PhotoFilterCore

final class ExportFileNameBoundaryTests: XCTestCase {
    func testPathSeparatorsAndSpacesAreRemoved() {
        XCTAssertEqual(ExportFileName.sanitizedBaseName("../내 사진/바다"), "내-사진-바다")
    }

    func testEmptyBaseNameFallsBack() {
        XCTAssertEqual(ExportFileName.sanitizedBaseName("...///"), "photo-filter")
    }

    func testMadeFileNameUsesSafeBaseAndExtension() {
        XCTAssertEqual(ExportFileName.make(baseName: "내 사진", uniqueID: "ABC/123", format: .jpeg(quality: 0.9)), "내-사진-ABC-123.jpg")
    }

    func testLongBaseNameIsBounded() {
        XCTAssertEqual(ExportFileName.sanitizedBaseName(String(repeating: "a", count: 100)).count, 60)
    }
}
