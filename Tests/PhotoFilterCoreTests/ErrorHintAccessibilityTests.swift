import XCTest
@testable import PhotoFilterCore

final class ErrorHintAccessibilityTests: XCTestCase {
    func testErrorHint() {
        XCTAssertEqual(ErrorAccessibilityText.hint(for: "  "), "다시 시도해 보세요")
        XCTAssertEqual(ErrorAccessibilityText.hint(for: "파일이 없어요"), "안내를 확인하고 다시 시도해 보세요")
    }
}
