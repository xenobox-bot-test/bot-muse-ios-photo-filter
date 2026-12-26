import XCTest
@testable import PhotoFilterCore
final class CategoryNamesUITests: XCTestCase {
    func testCategoryNamesForUI() { XCTAssertTrue(FilterCategory.tree.presetNamesText.contains("참나무")) }
}
