import XCTest
@testable import PhotoFilterCore
final class CategoryAllTreeCountTests: XCTestCase { func testCount() { XCTAssertGreaterThan(FilterCategory.tree.presets.count, 0) } }
