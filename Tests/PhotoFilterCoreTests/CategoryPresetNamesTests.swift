import XCTest
@testable import PhotoFilterCore
final class CategoryPresetNamesTests: XCTestCase {
    func testNamesIncludePresets() {
        XCTAssertTrue(FilterCategory.tree.presetNamesText.contains("참나무"))
        XCTAssertFalse(FilterCategory.tree.presetNamesText.contains("선명하게"))
    }
}
