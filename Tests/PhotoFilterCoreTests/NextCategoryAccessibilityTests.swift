import XCTest
@testable import PhotoFilterCore
final class NextCategoryAccessibilityTests: XCTestCase { func testName() { XCTAssertEqual(FilterCategory.place.nextCategoryName, "나무") } }
