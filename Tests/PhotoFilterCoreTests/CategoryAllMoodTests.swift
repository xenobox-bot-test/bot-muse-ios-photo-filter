import XCTest
@testable import PhotoFilterCore
final class CategoryAllMoodTests: XCTestCase { func testPresets() { XCTAssertFalse(FilterCategory.mood.presets.isEmpty) } }
