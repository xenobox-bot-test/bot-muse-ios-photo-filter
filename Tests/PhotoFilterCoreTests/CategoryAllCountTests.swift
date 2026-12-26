import XCTest
@testable import PhotoFilterCore
final class CategoryAllCountTests: XCTestCase { func testCount() { XCTAssertGreaterThan(FilterPreset.allCases.count, 0) } }
