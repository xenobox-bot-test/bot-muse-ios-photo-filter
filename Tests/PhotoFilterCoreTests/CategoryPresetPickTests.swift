import XCTest
@testable import PhotoFilterCore
final class CategoryPresetPickTests: XCTestCase {
    func testFirstAndLastPresetBelongToCategory() {
        for category in FilterCategory.allCases {
            XCTAssertEqual(category.firstPreset?.category, category)
            XCTAssertEqual(category.lastPreset?.category, category)
        }
    }
}
