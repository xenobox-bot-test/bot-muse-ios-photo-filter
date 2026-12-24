import Foundation
import XCTest
@testable import PhotoFilterCore

final class PersistenceSizeBoundaryTests: XCTestCase {
    private func makeURL(contents: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("json")
        try Data(contents.utf8).write(to: url)
        return url
    }

    func testOversizedPresetFileThrowsBoundaryError() throws {
        let store = PresetStore(fileURL: try makeURL(contents: String(repeating: " ", count: 100)))
        XCTAssertThrowsError(try store.load(maxBytes: 10)) { error in
            XCTAssertEqual(error as? PersistenceBoundaryError, .fileTooLarge(limit: 10))
        }
    }

    func testOversizedPhotoFileThrowsBoundaryError() throws {
        let store = PhotoLibraryStore(fileURL: try makeURL(contents: String(repeating: " ", count: 100)))
        XCTAssertThrowsError(try store.load(maxBytes: 10)) { error in
            XCTAssertEqual(error as? PersistenceBoundaryError, .fileTooLarge(limit: 10))
        }
    }

    func testMissingFileStillLoadsAsEmpty() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("json")
        XCTAssertEqual(try PresetStore(fileURL: url).load(maxBytes: 10).count, 0)
        XCTAssertEqual(try PhotoLibraryStore(fileURL: url).load(maxBytes: 10).count, 0)
    }
}
