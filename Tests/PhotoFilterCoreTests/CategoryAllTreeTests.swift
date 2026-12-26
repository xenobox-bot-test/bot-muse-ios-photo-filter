import XCTest
@testable import PhotoFilterCore
final class CategoryAllTreeTests: XCTestCase { func testPresets() { XCTAssertFalse(FilterCategory.tree.presets.isEmpty) } }
