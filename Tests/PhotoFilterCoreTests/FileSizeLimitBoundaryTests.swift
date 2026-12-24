import Foundation
import XCTest
@testable import PhotoFilterCore

final class FileSizeLimitBoundaryTests: XCTestCase {
    private func temporaryURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("json")
    }

    func testHugeLimitIsCapped() throws {
        let url = temporaryURL()
        try Data(repeating: 65, count: BoundedJSONFile.defaultMaxBytes + 1).write(to: url)
        XCTAssertThrowsError(try BoundedJSONFile.data(at: url, maxBytes: Int.max)) { error in
            XCTAssertEqual(error as? PersistenceBoundaryError, .fileTooLarge(limit: BoundedJSONFile.defaultMaxBytes))
        }
    }

    func testZeroLimitBecomesOne() throws {
        let url = temporaryURL()
        try Data([65, 66]).write(to: url)
        XCTAssertThrowsError(try BoundedJSONFile.data(at: url, maxBytes: 0)) { error in
            XCTAssertEqual(error as? PersistenceBoundaryError, .fileTooLarge(limit: 1))
        }
    }

    func testMissingFileReturnsNil() throws {
        XCTAssertNil(try BoundedJSONFile.data(at: temporaryURL(), maxBytes: Int.max))
    }
}
