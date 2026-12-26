import XCTest
@testable import PhotoFilterCore
final class PresetCategoryBadgeTests: XCTestCase {
    func testBadgeText() { XCTAssertEqual(FilterPreset.oak.categoryBadgeText, "[나무] 참나무") }
}
