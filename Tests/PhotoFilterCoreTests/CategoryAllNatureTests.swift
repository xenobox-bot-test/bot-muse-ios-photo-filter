import XCTest
@testable import PhotoFilterCore
final class CategoryAllNatureTests: XCTestCase { func testPresets() { XCTAssertFalse(FilterCategory.nature.presets.isEmpty) } }
