import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoClearAccessibilityTests: XCTestCase {
    func testPhotoClearAccessibilityText() {
        let selection = PhotoSelectionModel()
        XCTAssertEqual(selection.clearAccessibilityText, "사진 지우기")
    }
}
