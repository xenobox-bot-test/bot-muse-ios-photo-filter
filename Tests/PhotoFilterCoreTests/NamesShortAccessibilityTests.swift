import XCTest
@testable import PhotoFilterCore
final class NamesShortAccessibilityTests: XCTestCase {
    func testCategoryDisplayName() { XCTAssertEqual(FilterCategory.basic.displayName, "기본") }
}
