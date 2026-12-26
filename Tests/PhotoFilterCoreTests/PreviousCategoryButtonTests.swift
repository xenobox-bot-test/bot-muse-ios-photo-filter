import XCTest
@testable import PhotoFilterCore
final class PreviousCategoryButtonTests: XCTestCase { func testName() { XCTAssertEqual(FilterCategory.mood.previousCategoryName, "기본") } }
