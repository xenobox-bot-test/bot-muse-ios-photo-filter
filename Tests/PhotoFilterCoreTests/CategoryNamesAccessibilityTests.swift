import XCTest
@testable import PhotoFilterCore
final class CategoryNamesAccessibilityTests: XCTestCase {
    func testCategoryNamesAccessibility() { XCTAssertEqual(FilterCategory.tree.displayName, "나무") }
}
