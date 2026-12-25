import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoErrorTextTests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("h.json")));XCTAssertFalse(m.photoErrorText.isEmpty)} }
