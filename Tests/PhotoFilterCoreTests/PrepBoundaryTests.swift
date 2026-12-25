import XCTest
@testable import PhotoFilterCore
@MainActor final class PrepBoundaryTests: XCTestCase {
 func testEmptyTitleIgnoresAlbum(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("m.json")));XCTAssertEqual(m.addButtonTitle(title:" ",album:"여행"),"사진 정보 추가")}
 func testSummaryContainsCounts(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("n.json")));XCTAssertTrue(m.presetSummaryText.contains("남은"))}
}
