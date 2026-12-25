import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoSummaryUITests: XCTestCase { func testSummary(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("q.json")));XCTAssertFalse(m.photoFullSummaryText.isEmpty)} }
