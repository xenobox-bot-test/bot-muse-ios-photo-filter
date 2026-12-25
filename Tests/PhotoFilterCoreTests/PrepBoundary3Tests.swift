import XCTest
@testable import PhotoFilterCore
@MainActor final class PrepBoundary3Tests: XCTestCase { func testFullSummary(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("p.json")));XCTAssertTrue(m.photoFullSummaryText.contains("남은"))} }
