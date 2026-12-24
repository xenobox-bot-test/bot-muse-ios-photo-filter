import XCTest
@testable import PhotoFilterCore

final class ErrorMessageBoundaryTests: XCTestCase {
    func testEmptyMessageFallsBack() {
        XCTAssertEqual(ErrorAccessibilityText.normalized("  \n"), "알 수 없는 오류가 생겼어요")
    }

    func testMessageIsTrimmedAndBounded() {
        let message = ErrorAccessibilityText.normalized("  " + String(repeating: "가", count: 300))
        XCTAssertEqual(message.count, 200)
    }

    func testAccessibilityLabelUsesNormalizedMessage() {
        XCTAssertEqual(ErrorAccessibilityText.label(for: "  실패했어요  "), "오류, 실패했어요")
    }
}
