import XCTest
@testable import PhotoFilterCore
final class CategoryPositionAccessibilityTests: XCTestCase { func testText() { XCTAssertEqual(FilterCategory.nature.positionText, "자연 3/5") } }
