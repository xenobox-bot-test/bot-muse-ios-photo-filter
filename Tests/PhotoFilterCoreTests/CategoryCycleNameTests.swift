import XCTest
@testable import PhotoFilterCore
final class CategoryCycleNameTests: XCTestCase {
    func testNames() { XCTAssertEqual(FilterCategory.tree.displayName, "나무") }
}
