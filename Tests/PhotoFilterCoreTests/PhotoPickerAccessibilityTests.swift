import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoPickerAccessibilityTests: XCTestCase {
    func testPickerAccessibilityText() {
        let model = PhotoSelectionModel()
        XCTAssertEqual(model.pickerAccessibilityText, "사진 선택, 아직 사진이 없어요")
    }
}
