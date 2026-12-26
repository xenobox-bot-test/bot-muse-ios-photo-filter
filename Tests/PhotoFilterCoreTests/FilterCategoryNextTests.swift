import XCTest
@testable import PhotoFilterCore
final class FilterCategoryNextTests: XCTestCase {
    func testNext() {
        XCTAssertEqual(FilterCategory.basic.nextCategory, .mood)
        XCTAssertEqual(FilterCategory.tree.nextCategory, .basic)
    }
}
