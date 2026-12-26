import XCTest
@testable import PhotoFilterCore
final class CategoryRandomCountTests: XCTestCase {
    func testCount() { XCTAssertGreaterThan(FilterCategory.tree.presets.count, 1) }
}
