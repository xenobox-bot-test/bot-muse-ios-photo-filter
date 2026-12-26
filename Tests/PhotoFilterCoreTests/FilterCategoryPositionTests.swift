import XCTest
@testable import PhotoFilterCore
final class FilterCategoryPositionTests: XCTestCase {
    func testPosition() {
        XCTAssertEqual(FilterCategory.basic.positionText, "기본 1/5")
        XCTAssertEqual(FilterCategory.tree.positionText, "나무 5/5")
    }
}
