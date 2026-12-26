import XCTest
@testable import PhotoFilterCore
final class NextCategoryButtonTests: XCTestCase { func testName() { XCTAssertEqual(FilterCategory.mood.nextCategoryName, "자연") } }
