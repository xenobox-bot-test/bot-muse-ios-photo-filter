import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoFullSummaryTextTests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("l.json")));XCTAssertTrue(m.photoFullSummaryText.contains("최대"))} }
