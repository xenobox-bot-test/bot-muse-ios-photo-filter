import XCTest
@testable import PhotoFilterCore

final class ErrorMessageAccessibilityTests: XCTestCase {
    func testErrorMessageAccessibilityText() {
        XCTAssertEqual(ErrorAccessibilityText.label(for: "  실패  "), "오류, 실패")
        XCTAssertEqual(ErrorAccessibilityText.hint(for: ""), "다시 시도해 보세요")
    }
}
