import XCTest
@testable import PhotoFilterCore

final class AccessibilityLengthBoundaryTests: XCTestCase {
    func testBoundedTextUsesLimit() {
        XCTAssertEqual(AccessibilityText.bounded(String(repeating: "가", count: 300)).count, 200)
    }

    func testBoundedTextLimitIsClamped() {
        XCTAssertEqual(AccessibilityText.bounded("가나다", limit: 0), "가")
        XCTAssertEqual(AccessibilityText.bounded(String(repeating: "가", count: 300), limit: Int.max).count, 200)
    }

    func testPhotoSummaryIsBounded() {
        let photo = PhotoItem(title: String(repeating: "제", count: 120), album: String(repeating: "앨", count: 80), tags: (0..<20).map { String(repeating: "태", count: 40) + String($0) })
        XCTAssertLessThanOrEqual(photo.accessibilitySummaryText.count, 200)
    }
}
