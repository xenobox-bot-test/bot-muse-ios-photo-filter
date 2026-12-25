import XCTest
@testable import PhotoFilterCore
@MainActor final class RemainingPhotoUITests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("u2.json")));XCTAssertFalse(m.remainingPhotoText.isEmpty)} }
