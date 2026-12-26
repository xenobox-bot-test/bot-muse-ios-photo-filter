import XCTest
@testable import PhotoFilterCore
final class PresetCategorySummaryLineTests: XCTestCase {
    func testSummaryLineNamesCategoryAndPreset() {
        XCTAssertEqual(FilterPreset.oak.categorySummaryLine, "나무 카테고리, 참나무")
    }
}
