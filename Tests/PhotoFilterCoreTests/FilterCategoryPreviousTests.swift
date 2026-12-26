import XCTest
@testable import PhotoFilterCore
final class FilterCategoryPreviousTests: XCTestCase {
    func testPrevious() {
        XCTAssertNil(FilterCategory.basic.previousCategory)
        XCTAssertEqual(FilterCategory.basic.previousCategoryName, "전체")
        XCTAssertEqual(FilterCategory.tree.previousCategory, .place)
    }
}
