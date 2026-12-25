import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoSummaryTextTests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("j.json")));XCTAssertTrue(m.photoSummaryText.contains("사진"))} }
