import XCTest
@testable import PhotoFilterCore
final class PresetCategoryAccessibilityTests: XCTestCase {
    func testAccessibilityTextNamesPresetAndPosition() {
        XCTAssertTrue(FilterPreset.oak.categoryAccessibilityText.hasPrefix("참나무, 나무 "))
    }
}
