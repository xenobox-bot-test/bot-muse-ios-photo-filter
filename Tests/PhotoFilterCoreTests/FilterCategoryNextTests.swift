import XCTest
@testable import PhotoFilterCore
final class FilterCategoryNextTests: XCTestCase {
    func testNext() {
        XCTAssertEqual(FilterCategory.basic.nextCategory, .mood)
        XCTAssertNil(FilterCategory.tree.nextCategory)
        XCTAssertEqual(FilterCategory.tree.nextCategoryName, "전체")
    }
}
