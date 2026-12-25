import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoLimitUITests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("u0.json")));XCTAssertFalse(m.photoLimitText.isEmpty)} }
