import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoCountUITests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("w.json")));XCTAssertFalse(m.photoCountText.isEmpty)} }
