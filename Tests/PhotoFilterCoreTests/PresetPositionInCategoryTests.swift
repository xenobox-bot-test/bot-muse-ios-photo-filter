import XCTest
@testable import PhotoFilterCore
final class PresetPositionInCategoryTests: XCTestCase {
    func testPositionTextNamesCategoryAndCounts() {
        XCTAssertTrue(FilterPreset.oak.positionInCategoryText.hasPrefix("나무 "))
        XCTAssertTrue(FilterPreset.oak.positionInCategoryText.contains("/"))
    }
}
