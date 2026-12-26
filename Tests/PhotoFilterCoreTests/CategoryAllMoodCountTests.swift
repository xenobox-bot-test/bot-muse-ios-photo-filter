import XCTest
@testable import PhotoFilterCore
final class CategoryAllMoodCountTests: XCTestCase { func testCount() { XCTAssertGreaterThan(FilterCategory.mood.presets.count, 0) } }
