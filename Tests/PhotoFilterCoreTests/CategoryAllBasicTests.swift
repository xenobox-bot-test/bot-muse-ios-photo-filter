import XCTest
@testable import PhotoFilterCore
final class CategoryAllBasicTests: XCTestCase { func testPresets() { XCTAssertFalse(FilterCategory.basic.presets.isEmpty) } }
