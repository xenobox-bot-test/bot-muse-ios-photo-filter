import XCTest
@testable import PhotoFilterCore
final class CategoryAllPlaceTests: XCTestCase { func testPresets() { XCTAssertFalse(FilterCategory.place.presets.isEmpty) } }
