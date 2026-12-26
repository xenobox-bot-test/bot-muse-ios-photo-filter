import XCTest
@testable import PhotoFilterCore
final class CategoryEdgeNameUITests: XCTestCase {
    func testNames() {
        XCTAssertEqual(FilterCategory.tree.firstPreset?.displayName, "선인장")
        XCTAssertNotNil(FilterCategory.tree.lastPreset)
    }
}
