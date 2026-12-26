import XCTest
@testable import PhotoFilterCore
final class CategoryEdgeAccessibilityTests: XCTestCase {
    func testEdgeNames() {
        XCTAssertEqual(FilterCategory.basic.firstPreset?.displayName, "원본")
        XCTAssertEqual(FilterCategory.basic.lastPreset?.displayName, "흑백")
    }
}
