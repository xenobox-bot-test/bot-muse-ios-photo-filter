import XCTest
@testable import PhotoFilterCore

final class ErrorAccessibilityTextTests: XCTestCase {
    func testImageErrorAccessibilityLabel() {
        XCTAssertEqual(ErrorAccessibilityText.label(for: "이미지를 읽을 수 없어요"), "오류, 이미지를 읽을 수 없어요")
    }

    func testPresetErrorAccessibilityLabel() {
        XCTAssertEqual(ErrorAccessibilityText.label(for: "프리셋 이름을 입력해 주세요"), "오류, 프리셋 이름을 입력해 주세요")
    }

    func testExportErrorAccessibilityLabel() {
        XCTAssertEqual(ErrorAccessibilityText.label(for: "사진을 내보낼 수 없어요"), "오류, 사진을 내보낼 수 없어요")
    }
}
