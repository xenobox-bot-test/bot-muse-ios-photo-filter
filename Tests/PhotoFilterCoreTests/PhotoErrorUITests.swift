import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoErrorUITests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("s.json")));XCTAssertFalse(m.photoErrorText.isEmpty)} }
