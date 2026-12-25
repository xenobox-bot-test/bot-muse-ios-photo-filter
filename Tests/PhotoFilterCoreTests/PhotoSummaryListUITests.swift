import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoSummaryListUITests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("y.json")));XCTAssertTrue(m.photoFullSummaryText.contains("최대"))} }
