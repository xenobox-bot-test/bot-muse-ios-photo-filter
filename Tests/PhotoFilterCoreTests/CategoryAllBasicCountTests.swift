import XCTest
@testable import PhotoFilterCore
final class CategoryAllBasicCountTests: XCTestCase { func testCount() { XCTAssertGreaterThan(FilterCategory.basic.presets.count, 0) } }
