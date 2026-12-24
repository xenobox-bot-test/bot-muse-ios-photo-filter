import Foundation
import XCTest
@testable import PhotoFilterCore

final class StorePathBoundaryTests: XCTestCase {
    func testPresetStoreRejectsRemoteURL() throws {
        let store = PresetStore(fileURL: try XCTUnwrap(URL(string: "https://example.com/presets.json")))
        XCTAssertThrowsError(try store.load()) { XCTAssertEqual($0 as? PersistenceBoundaryError, .invalidFileURL) }
        XCTAssertThrowsError(try store.save([])) { XCTAssertEqual($0 as? PersistenceBoundaryError, .invalidFileURL) }
    }

    func testPhotoStoreRejectsRemoteURL() throws {
        let store = PhotoLibraryStore(fileURL: try XCTUnwrap(URL(string: "https://example.com/photos.json")))
        XCTAssertThrowsError(try store.load()) { XCTAssertEqual($0 as? PersistenceBoundaryError, .invalidFileURL) }
        XCTAssertThrowsError(try store.save([])) { XCTAssertEqual($0 as? PersistenceBoundaryError, .invalidFileURL) }
    }

    func testMissingFileURLLoadsEmpty() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        XCTAssertTrue(try PresetStore(fileURL: url).load().isEmpty)
    }
}
